resource "azurerm_user_assigned_identity" "func_uami" {
  name                = "id-func-sharecleanup-${var.prefix}-${var.location_short}-001"
  location            = azurerm_resource_group.cleanup_rg.location
  resource_group_name = azurerm_resource_group.cleanup_rg.name
  tags                = local.lower_case_tags
}

# Backend Utility Storage Account & Private Endpoints (blob, file, queue, table)
resource "azurerm_storage_account" "func_backend" {
  name                          = local.storage_name_func
  resource_group_name           = azurerm_resource_group.cleanup_rg.name
  location                      = azurerm_resource_group.cleanup_rg.location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  public_network_access_enabled = true
  shared_access_key_enabled     = true
  min_tls_version               = "TLS1_2"
  tags                          = local.lower_case_tags
}

# Pre-create the Function App content share via ARM control plane (works even with public_network_access_enabled = false)
resource "azurerm_storage_share" "func_content_share" {
  name               = lower(local.func_app_name)
  storage_account_id = azurerm_storage_account.func_backend.id
  quota              = 5
}

resource "azurerm_storage_container" "func_releases" {
  name                  = "function-releases"
  storage_account_id    = azurerm_storage_account.func_backend.id
  container_access_type = "private"
}

resource "azurerm_private_endpoint" "func_backend_pe" {
  for_each            = local.storage_subresources
  name                = "pe-${local.storage_name_func}-${var.prefix}-${each.key}"
  location            = azurerm_resource_group.cleanup_rg.location
  resource_group_name = azurerm_resource_group.cleanup_rg.name
  subnet_id           = var.pesubnet_id
  tags                = local.lower_case_tags

  private_service_connection {
    name                           = "psc-${each.key}-${var.prefix}-funcbackend"
    private_connection_resource_id = azurerm_storage_account.func_backend.id
    subresource_names              = [each.key]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "dns-${each.key}-${var.prefix}-funcbackend"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.dns_zones[each.key].id]
  }
}

# Inbound Private Endpoint for Function App (sites)
resource "azurerm_private_endpoint" "func_sites_pe" {
  name                = "pe-${azurerm_windows_function_app.cleanup_func.name}-${var.prefix}-sites"
  location            = azurerm_resource_group.cleanup_rg.location
  resource_group_name = azurerm_resource_group.cleanup_rg.name
  subnet_id           = var.pesubnet_id
  tags                = local.lower_case_tags

  private_service_connection {
    name                           = "psc-sites-${var.prefix}-func"
    private_connection_resource_id = azurerm_windows_function_app.cleanup_func.id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "dns-sites-${var.prefix}-func"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.dns_zones["sites"].id]
  }
}

resource "azurerm_storage_account_network_rules" "func_backend_fw" {
  storage_account_id = azurerm_storage_account.func_backend.id
  default_action     = "Deny"
  bypass             = ["AzureServices", "Metrics", "Logging"]
  ip_rules           = var.allow_list_ip
  depends_on         = [azurerm_private_endpoint.func_backend_pe]
}

# Elastic Premium Service Plan
resource "azurerm_service_plan" "func_plan" {
  name                = "asp-func-sharecleanup-${var.prefix}-${var.location_short}-001"
  resource_group_name = azurerm_resource_group.cleanup_rg.name
  location            = azurerm_resource_group.cleanup_rg.location
  os_type             = "Windows"
  sku_name            = "EP1"
  tags                = local.lower_case_tags
}

# Azure Function App
resource "azurerm_windows_function_app" "cleanup_func" {
  name                          = local.func_app_name
  resource_group_name           = azurerm_resource_group.cleanup_rg.name
  location                      = azurerm_resource_group.cleanup_rg.location
  service_plan_id               = azurerm_service_plan.func_plan.id
  storage_account_name          = azurerm_storage_account.func_backend.name
  storage_uses_managed_identity = true

  public_network_access_enabled = false
  virtual_network_subnet_id     = azurerm_subnet.funcsubnet.id
  https_only                    = true

  # Automatically packages and deploys the PowerShell script folder
  #zip_deploy_file = data.archive_file.func_zip.output_path

  tags = local.lower_case_tags

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.func_uami.id]
  }

  site_config {
    ftps_state                    = "Disabled"
    minimum_tls_version           = "1.2"
    vnet_route_all_enabled        = true
    ip_restriction_default_action = "Deny"

    application_stack {
      powershell_core_version = "7.6"
    }
  }

  app_settings = {
    "WEBSITE_RUN_FROM_PACKAGE"                     = "https://${azurerm_storage_account.func_backend.name}.blob.core.windows.net/${azurerm_storage_container.func_releases.name}/XDriveCleanup-${var.prefix}.zip"
    "WEBSITE_RUN_FROM_PACKAGE_BLOB_MI_RESOURCE_ID" = azurerm_user_assigned_identity.func_uami.id
    "WEBSITE_VNET_ROUTE_ALL"                       = "1"
    "WEBSITE_CONTENTOVERVNET"                      = "1"
    "WEBSITE_DNS_SERVER"                           = "168.63.129.16"
    "AzureWebJobsStorage__accountName"             = azurerm_storage_account.func_backend.name
    "AzureWebJobsStorage__credential"              = "managedidentity"
    "AzureWebJobsStorage__clientId"                = azurerm_user_assigned_identity.func_uami.client_id
    "WEBSITE_CONTENTAZUREFILECONNECTIONSTRING"     = azurerm_storage_account.func_backend.primary_connection_string
    "WEBSITE_CONTENTSHARE"                         = lower(local.func_app_name)
    "APPLICATIONINSIGHTS_CONNECTION_STRING"        = azurerm_application_insights.func_appins.connection_string

    # Parameters read dynamically by run.ps1
    "TARGET_STORAGE_ACCOUNT" = var.target_storage_account_name
    "TARGET_FILE_SHARES"     = join(",", var.target_file_share_names)
    "TARGET_CUTOFF_HOURS"    = tostring(var.cutoff_hours)
    "UAMI_CLIENT_ID"         = azurerm_user_assigned_identity.func_uami.client_id
  }

  depends_on = [
    azurerm_storage_share.func_content_share,
    azurerm_private_endpoint.func_backend_pe,
    azurerm_private_dns_zone_virtual_network_link.vnet_links,
    azurerm_subnet.funcsubnet,
    azurerm_storage_account_network_rules.func_backend_fw
  ]
}

resource "terraform_data" "deploy_func_zip" {
  triggers_replace = [
    data.archive_file.func_zip.output_sha256,
    azurerm_windows_function_app.cleanup_func.id
  ]

  provisioner "local-exec" {
    command = "az functionapp deployment source config-zip --subscription ${split("/", azurerm_resource_group.cleanup_rg.id)[2]} --resource-group ${azurerm_resource_group.cleanup_rg.name} --name ${azurerm_windows_function_app.cleanup_func.name} --src ${data.archive_file.func_zip.output_path}"
  }

  depends_on = [
    azurerm_windows_function_app.cleanup_func,
    azurerm_private_endpoint.func_sites_pe,
    azurerm_private_dns_zone_virtual_network_link.vnet_links
  ]
}
