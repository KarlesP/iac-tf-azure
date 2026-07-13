# Private DNS Zones for Storage Services
resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.function_app_rg.name
}

resource "azurerm_private_dns_zone" "file" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = azurerm_resource_group.function_app_rg.name
}

resource "azurerm_private_dns_zone" "queue" {
  name                = "privatelink.queue.core.windows.net"
  resource_group_name = azurerm_resource_group.function_app_rg.name
}

resource "azurerm_private_dns_zone" "table" {
  name                = "privatelink.table.core.windows.net"
  resource_group_name = azurerm_resource_group.function_app_rg.name
}

# VNet Links for Storage DNS Zones
resource "azurerm_private_dns_zone_virtual_network_link" "blob_link" {
  name                  = "link-blob-${var.vnet_name}"
  resource_group_name   = azurerm_resource_group.function_app_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.function_vnet.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "file_link" {
  name                  = "link-file-${var.vnet_name}"
  resource_group_name   = azurerm_resource_group.function_app_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.file.name
  virtual_network_id    = azurerm_virtual_network.function_vnet.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "queue_link" {
  name                  = "link-queue-${var.vnet_name}"
  resource_group_name   = azurerm_resource_group.function_app_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.queue.name
  virtual_network_id    = azurerm_virtual_network.function_vnet.id
  registration_enabled  = false
}

resource "azurerm_private_dns_zone_virtual_network_link" "table_link" {
  name                  = "link-table-${var.vnet_name}"
  resource_group_name   = azurerm_resource_group.function_app_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.table.name
  virtual_network_id    = azurerm_virtual_network.function_vnet.id
  registration_enabled  = false
}
