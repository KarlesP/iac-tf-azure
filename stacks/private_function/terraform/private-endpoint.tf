resource "azurerm_private_endpoint" "function_app_private_endpoint" {
  name                = "pe-${var.function_app_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "pe-conn-${var.function_app_name}"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_linux_function_app.main.id
    subresource_names              = ["sites"]
  }

  private_dns_zone_group {
    name                 = "dzg-${var.function_app_name}"
    private_dns_zone_ids = [azurerm_private_dns_zone.function_app_dns.id]
  }
}

resource "azurerm_app_service_virtual_network_swift_connection" "function_vnet_integration" {
  app_service_id = azurerm_linux_function_app.main.id
  subnet_id      = azurerm_subnet.function_app_subnet.id
}