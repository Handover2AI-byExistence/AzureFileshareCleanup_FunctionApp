resource "azurerm_application_insights" "func_appins" {
  name                = "appi-func-shareleanup-${var.prefix}-${var.location_short}-001"
  location            = azurerm_resource_group.cleanup_rg.location
  resource_group_name = azurerm_resource_group.cleanup_rg.name
  workspace_id        = data.azurerm_log_analytics_workspace.law.id
  application_type    = "web"
  tags                = local.lower_case_tags
}
