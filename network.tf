resource "azurerm_subnet" "funcsubnet" {
  name                            = "${var.func_snet}-${var.prefix}-${var.location_short}-001"
  resource_group_name             = var.rg_network
  virtual_network_name            = var.virtual_network_id
  address_prefixes                = var.func_subnet_range
  default_outbound_access_enabled = false

  delegation {
    name = "Microsoft.Web.serverFarms"
    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}
