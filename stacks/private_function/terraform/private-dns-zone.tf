resource "azurerm_private_dns_zone" "function_app_dns" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = azurerm_resource_group.function_app_rg.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "function_app_dns_link" {
  name                  = "link-${var.vnet_name}"
  resource_group_name   = azurerm_resource_group.function_app_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.function_app_dns.name
  virtual_network_id    = azurerm_virtual_network.function_vnet.id
  registration_enabled  = false
}