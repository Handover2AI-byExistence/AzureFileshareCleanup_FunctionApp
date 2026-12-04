data "azurerm_private_dns_zone" "dns_zones" {
  for_each            = local.dns_zones
  provider            = azurerm.connectivity
  name                = each.value
  resource_group_name = var.dns_zone_rg

  depends_on = [azurerm_azurerm_private_dns_zone.cleanup_zones]
}

# ---------------------------------------------------------------------------
# Package PowerShell Function Code into a Zip
# ---------------------------------------------------------------------------
data "archive_file" "func_zip" {
  type        = "zip"
  source_dir  = "./functionapp"
  output_path = "./builds/ShareCleanup-${var.prefix}.zip"
}

data "azurerm_log_analytics_workspace" "law" {
  provider            = azurerm.management
  name                = var.log_analytics_workspace_name
  resource_group_name = var.log_analytics_workspace_rg
}
