resource "azurerm_private_dns_zone_virtual_network_link" "vnet_links" {
  for_each            = local.dns_zones
  provider            = azurerm.connectivity
  name                = "${each.key}link-${var.prefix}"
  private_dns_zone_id = data.azurerm_private_dns_zone.dns_zones[each.key].id
  virtual_network_id  = var.virtual_network_id

  lifecycle { ignore_changes = all }
}
