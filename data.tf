# ---------------------------------------------------------------------------
# Data Sources: Reference Existing AVD Infrastructure
# ---------------------------------------------------------------------------
data "azurerm_virtual_network" "avd_vnet" {
  name                = var.vnet_name
  resource_group_name = var.vnet_rg_name
}

data "azurerm_subnet" "pe_subnet" {
  name                 = var.pe_subnet_name
  virtual_network_name = data.azurerm_virtual_network.avd_vnet.name
  resource_group_name  = var.vnet_rg_name
}

data "azurerm_storage_account" "avd_storage" {
  name                = var.avd_storage_account_name
  resource_group_name = var.avd_storage_rg_name
}
