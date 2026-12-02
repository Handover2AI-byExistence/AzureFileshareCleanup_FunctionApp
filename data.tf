data "azurerm_private_dns_zone" "dns_zones" {
  for_each            = local.dns_zones
  provider            = azurerm.connectivity
  name                = each.value
  resource_group_name = var.dns_zone_rg
}

# ---------------------------------------------------------------------------
# Package PowerShell Function Code into a Zip
# ---------------------------------------------------------------------------
data "archive_file" "func_zip" {
  type        = "zip"
  source_dir  = "${path.module}/functionapp"
  output_path = "${path.module}/builds/XDriveCleanup-${var.prefix}.zip"
}

data "azurerm_log_analytics_workspace" "law" {
  provider            = azurerm.management
  name                = var.log_analytics_workspace_name
  resource_group_name = var.log_analytics_workspace_rg
}
