# ---------------------------------------------------------------------------
# Hub Private DNS Zones & VNet Links
# ---------------------------------------------------------------------------
locals {
  dns_zones = {
    blob  = "privatelink.blob.core.windows.net"
    file  = "privatelink.file.core.windows.net"
    queue = "privatelink.queue.core.windows.net"
    table = "privatelink.table.core.windows.net"
    sites = "privatelink.azurewebsites.net"
  }
}

data "azurerm_private_dns_zone" "hub_zones" {
  for_each            = local.dns_zones
  provider            = azurerm.hub
  name                = each.value
  resource_group_name = var.hub_dns_zone_rg
}

resource "azurerm_private_dns_zone_virtual_network_link" "vnet_links" {
  for_each              = local.dns_zones
  provider              = azurerm.hub
  name                  = "${each.key}link-${var.prefix}"
  resource_group_name   = var.hub_dns_zone_rg
  private_dns_zone_name = data.azurerm_private_dns_zone.hub_zones[each.key].name
  virtual_network_id    = var.virtual_network_id

  lifecycle { ignore_changes = all }
}

# ---------------------------------------------------------------------------
# Outbound Delegated Subnet for Function App
# ---------------------------------------------------------------------------
resource "azurerm_subnet" "func_outbound" {
  name                            = "snet-func-outbound-${var.prefix}"
  resource_group_name             = var.vnet_resource_group_name
  virtual_network_name            = var.virtual_network_name
  address_prefixes                = [var.outbound_subnet_prefix]
  default_outbound_access_enabled = false

  delegation {
    name = "Microsoft.Web.serverfarms"
    service_delegation {
      name    = "Microsoft.Web/serverfarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

# ---------------------------------------------------------------------------
# User-Assigned Managed Identity
# ---------------------------------------------------------------------------
resource "azurerm_user_assigned_identity" "func_uami" {
  name                = "id-func-xdrivecleanup-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
}

# ---------------------------------------------------------------------------
# Backend Utility Storage Account & Private Endpoints (blob, file, queue, table)
# ---------------------------------------------------------------------------
resource "azurerm_storage_account" "func_backend" {
  # Storage names must be 3-24 lowercase alphanumeric chars
  name                          = substr(replace("stfuncxdrive${var.prefix}", "-", ""), 0, 24)
  resource_group_name           = var.resource_group_name
  location                      = var.location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  public_network_access_enabled = false
  shared_access_key_enabled     = true
  min_tls_version               = "TLS1_2"
}

locals {
  storage_subresources = toset(["blob", "file", "queue", "table"])
}

resource "azurerm_private_endpoint" "func_backend_pe" {
  for_each            = local.storage_subresources
  name                = "pe-func-backend-${each.key}-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.pe_subnet_id

  private_service_connection {
    name                           = "pe-func-backend-${each.key}-conn"
    private_connection_resource_id = azurerm_storage_account.func_backend.id
    subresource_names              = [each.key]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.hub_zones[each.key].id]
  }
}

# ---------------------------------------------------------------------------
# Log Analytics & Application Insights
# ---------------------------------------------------------------------------
resource "azurerm_log_analytics_workspace" "func_law" {
  name                = "log-func-xdrivecleanup-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_application_insights" "func_appins" {
  name                = "appins-func-xdrivecleanup-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = azurerm_log_analytics_workspace.func_law.id
  application_type    = "web"
}

# ---------------------------------------------------------------------------
# Package PowerShell Function Code into a Zip
# ---------------------------------------------------------------------------
data "archive_file" "func_zip" {
  type        = "zip"
  source_dir  = "${path.module}/functionapp"
  output_path = "${path.module}/builds/XDriveCleanup-${var.prefix}.zip"
}

# ---------------------------------------------------------------------------
# Elastic Premium Service Plan & Windows Function App
# ---------------------------------------------------------------------------
resource "azurerm_service_plan" "func_plan" {
  name                = "asp-func-xdrivecleanup-${var.prefix}"
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Windows"
  sku_name            = "EP1"
}

resource "azurerm_windows_function_app" "cleanup_func" {
  name                          = "func-xdrivecleanup-${var.prefix}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  service_plan_id               = azurerm_service_plan.func_plan.id
  storage_account_name          = azurerm_storage_account.func_backend.name
  storage_uses_managed_identity = true

  public_network_access_enabled = false
  virtual_network_subnet_id     = azurerm_subnet.func_outbound.id
  vnet_route_all_enabled        = true
  https_only                    = true

  # Automatically packages and deploys the PowerShell script folder
  zip_deploy_file = data.archive_file.func_zip.output_path

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.func_uami.id]
  }

  site_config {
    ftps_state             = "Disabled"
    minimum_tls_version    = "1.2"
    vnet_route_all_enabled = true

    application_stack {
      powershell_core_version = "7.4"
    }
  }

  app_settings = {
    "WEBSITE_RUN_FROM_PACKAGE"                 = "1"
    "WEBSITE_VNET_ROUTE_ALL"                   = "1"
    "WEBSITE_DNS_SERVER"                       = "168.63.129.16"
    "AzureWebJobsStorage__accountName"         = azurerm_storage_account.func_backend.name
    "AzureWebJobsStorage__credential"          = "managedidentity"
    "AzureWebJobsStorage__clientId"            = azurerm_user_assigned_identity.func_uami.client_id
    "WEBSITE_CONTENTAZUREFILECONNECTIONSTRING" = azurerm_storage_account.func_backend.primary_connection_string
    "WEBSITE_CONTENTSHARE"                     = lower("func-xdrivecleanup-${var.prefix}")
    "WEBSITE_CONTENTAZUREFILE_ACCOUNTNAME"     = azurerm_storage_account.func_backend.name
    "WEBSITE_CONTENTAZUREFILE_CLIENTID"        = azurerm_user_assigned_identity.func_uami.client_id
    "WEBSITE_CONTENTAZUREFILE_CREDENTIAL"      = "managedidentity"
    "APPLICATIONINSIGHTS_CONNECTION_STRING"    = azurerm_application_insights.func_appins.connection_string

    # Parameters read dynamically by run.ps1
    "TARGET_STORAGE_ACCOUNT"                   = var.avd_storage_account_name
    "TARGET_FILE_SHARE"                        = var.avd_file_share_name
    "TARGET_CUTOFF_HOURS"                      = tostring(var.cutoff_hours)
    "UAMI_CLIENT_ID"                           = azurerm_user_assigned_identity.func_uami.client_id
  }

  depends_on = [
    azurerm_private_endpoint.func_backend_pe,
    azurerm_private_dns_zone_virtual_network_link.vnet_links
  ]
}

# ---------------------------------------------------------------------------
# Inbound Private Endpoint for Function App (sites)
# ---------------------------------------------------------------------------
resource "azurerm_private_endpoint" "func_sites_pe" {
  name                = "pe-func-sites-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.pe_subnet_id
  private_service_connection {
    name                           = "pe-func-sites-conn"
    private_connection_resource_id = azurerm_windows_function_app.cleanup_func.id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.hub_zones["sites"].id]
  }
}
