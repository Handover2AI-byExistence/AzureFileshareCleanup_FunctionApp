# Input binding required by Azure Functions TimerTrigger
param($Timer)

# Parameters read dynamically from Function App Environment Variables
$storageAccount = $env:TARGET_STORAGE_ACCOUNT
$fileShares = ($env:TARGET_FILE_SHARES -split ',') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
$cutoffHours = [int]$env:TARGET_CUTOFF_HOURS
$clientId = $env:UAMI_CLIENT_ID

# 1. Zero-Dependency Token Acquisition via User-Assigned Managed Identity
function Get-ManagedIdentityToken {
    param(
        [string]$resource,
        [string]$userAssignedClientId
    )
    
    if (-not $env:IDENTITY_ENDPOINT -or -not $env:IDENTITY_HEADER) {
        throw "Managed Identity environment variables are missing on this Function App."
    }
    
    $tokenUrl = "$($env:IDENTITY_ENDPOINT)?api-version=2019-08-01&resource=$([System.Uri]::EscapeDataString($resource))&client_id=$([System.Uri]::EscapeDataString($userAssignedClientId))"
    $headers = @{ "X-Identity-Header" = $env:IDENTITY_HEADER }
    
    try {
        $response = Invoke-RestMethod -Method Get -Uri $tokenUrl -Headers $headers -ErrorAction Stop
        return $response.access_token
    }
    catch {
        $errDetail = $_.ErrorDetails.Message
        throw "Failed to acquire Managed Identity token: $($_.Exception.Message) | Details: $errDetail"
    }
}

$tokenResource = "https://storage.azure.com"
$bearerToken = Get-ManagedIdentityToken -resource $tokenResource -userAssignedClientId $clientId

function Escape-PathSegments {
    param([string]$p)
    if ([string]::IsNullOrEmpty($p)) { return "" }
    return (($p -split '/') | ForEach-Object { [System.Uri]::EscapeDataString($_) }) -join '/'
}

function Invoke-FileList {
    param([string]$shareName, [string]$dirPath, [string]$marker)
    
    $base = "https://$storageAccount.file.core.windows.net/$($shareName.Trim('/'))"
    if (-not [string]::IsNullOrEmpty($dirPath)) {
        $escaped = Escape-PathSegments -p $dirPath
        if (-not [string]::IsNullOrEmpty($escaped)) { $base += "/$escaped" }
    }
    
    $query = "restype=directory&comp=list&include=Timestamps"
    if (-not [string]::IsNullOrEmpty($marker)) { $query += "&marker=$([System.Uri]::EscapeDataString($marker))" }
    $url = "$base`?$query"
    
    $h = @{
        "Authorization"            = "Bearer $bearerToken"
        "x-ms-version"             = "2023-08-03"
        "x-ms-date"                = (Get-Date).ToUniversalTime().ToString("R")
        "x-ms-file-request-intent" = "backup"
        "Accept"                   = "application/xml"
    }
    
    try {
        $raw = Invoke-RestMethod -Method Get -Uri $url -Headers $h -ErrorAction Stop
        if ($raw -is [System.Xml.XmlDocument]) { return $raw }
        $clean = ([string]$raw).Trim() -replace "^ï»¿", "" -replace "^[^<]+", ""
        return [xml]$clean
    }
    catch {
        Write-Error "Failed to list directory '$shareName/$dirPath': $($_.Exception.Message)"
        return $null
    }
}

function Remove-AzureFile {
    param([string]$shareName, [string]$filePath)
    
    $escapedPath = Escape-PathSegments -p $filePath
    $url = "https://$storageAccount.file.core.windows.net/$shareName/$escapedPath"
    $h = @{
        "Authorization"            = "Bearer $bearerToken"
        "x-ms-version"             = "2023-08-03"
        "x-ms-date"                = (Get-Date).ToUniversalTime().ToString("R")
        "x-ms-file-request-intent" = "backup"
    }
    
    try {
        Invoke-RestMethod -Method Delete -Uri $url -Headers $h -ErrorAction Stop
        Write-Information "DELETED: [$shareName] $filePath" -InformationAction Continue
    }
    catch {
        if ($_.Exception.Response.StatusCode.value__ -eq 409) {
            try {
                $propHeaders = @{
                    "Authorization"             = "Bearer $bearerToken"
                    "x-ms-version"              = "2023-08-03"
                    "x-ms-date"                 = (Get-Date).ToUniversalTime().ToString("R")
                    "x-ms-file-request-intent"  = "backup"
                    "x-ms-file-attributes"      = "None"
                    "x-ms-file-permission"      = "Preserve"
                    "x-ms-file-creation-time"   = "Preserve"
                    "x-ms-file-last-write-time" = "Preserve"
                }
                Invoke-RestMethod -Method Put -Uri "$url`?comp=properties" -Headers $propHeaders -ErrorAction Stop | Out-Null

                $retryHeaders = @{
                    "Authorization"            = "Bearer $bearerToken"
                    "x-ms-version"             = "2023-08-03"
                    "x-ms-date"                = (Get-Date).ToUniversalTime().ToString("R")
                    "x-ms-file-request-intent" = "backup"
                }
                Invoke-RestMethod -Method Delete -Uri $url -Headers $retryHeaders -ErrorAction Stop | Out-Null
                Write-Information "CLEARED READONLY & DELETED: [$shareName] $filePath" -InformationAction Continue
                return
            }
            catch {
                Write-Error "Failed to delete read-only file [$shareName] ${filePath}. Error: $($_.Exception.Message)"
                return
            }
        }
        Write-Error "Failed to delete [$shareName] ${filePath}. Error: $($_.Exception.Message)"
    }
}

# Main Execution Loop across all Partner File Shares
$cutoffUtc = (Get-Date).ToUniversalTime().AddHours(-1 * [int]$cutoffHours)
Write-Information "Starting Cleanup Routine. Cutoff Threshold UTC: $($cutoffUtc.ToString('u'))" -InformationAction Continue

foreach ($share in $fileShares) {
    Write-Information "=== Processing File Share: $share ===" -InformationAction Continue
    $stack = New-Object System.Collections.Generic.Stack[string]
    $stack.Push("") 

    while ($stack.Count -gt 0) {
        $dir = $stack.Pop()
        $marker = ""
        Write-Information "Scanning directory: '[$share]/$dir'" -InformationAction Continue
        
        do {
            $xml = Invoke-FileList -shareName $share -dirPath $dir -marker $marker
            if (-not $xml) { break }
            
            $dirNodes = $xml.SelectNodes("//Entries/Directory")
            if ($dirNodes) {
                foreach ($d in $dirNodes) {
                    $dirName = $d.SelectSingleNode("Name").InnerText
                    $child = if ([string]::IsNullOrEmpty($dir)) { $dirName } else { "$dir/$dirName" }
                    $stack.Push($child)
                }
            }
            
            $fileNodes = $xml.SelectNodes("//Entries/File")
            if ($fileNodes) {
                foreach ($f in $fileNodes) {
                    $fileName = $f.SelectSingleNode("Name").InnerText
                    $fullPath = if ([string]::IsNullOrEmpty($dir)) { $fileName } else { "$dir/$fileName" }
                    $lmNode = $f.SelectSingleNode("Properties/Last-Modified")
                    
                    if ($lmNode -and -not [string]::IsNullOrEmpty($lmNode.InnerText)) {
                        $parsedUtc = [DateTime]::Parse($lmNode.InnerText).ToUniversalTime()
                        if ($parsedUtc -lt $cutoffUtc) {
                            Remove-AzureFile -shareName $share -filePath $fullPath
                        }
                    }
                    else {
                        Write-Warning "No Last-Modified timestamp returned for: [$share] $fullPath"
                    }
                }
            }
            
            $nextMarkerNode = $xml.SelectSingleNode("//NextMarker")
            $marker = if ($nextMarkerNode -and -not [string]::IsNullOrEmpty($nextMarkerNode.InnerText)) { $nextMarkerNode.InnerText.Trim() } else { "" }
            
        } while (-not [string]::IsNullOrEmpty($marker))
    }
}

Write-Information "Cleanup Routine Finished." -InformationAction Continue
