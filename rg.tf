resource "azurerm_resource_group" "cleanup_rg" {
  name     = "rg-${var.prefix}-${var.location_short}-${var.rg_cleanup}"
  location = var.location
  tags     = local.lower_case_tags
}
