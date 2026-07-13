# Network Security Group for Function App subnet
resource "azurerm_network_security_group" "function_nsg" {
  name                = "nsg-${var.function_subnet_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name

  security_rule {
    name                       = "Allow-Outbound-To-Internet"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "Internet"
  }

  security_rule {
    name                       = "Allow-Outbound-To-Storage"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "Storage"
  }
}

# Network Security Group for Private Endpoint subnet
resource "azurerm_network_security_group" "private_endpoint_nsg" {
  name                = "nsg-${var.private_endpoint_subnet_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name

  security_rule {
    name                       = "Allow-Inbound-From-Functions"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.function_subnet_prefix
    destination_address_prefix = "*"
  }
}

# Associate NSG with Function subnet
resource "azurerm_subnet_network_security_group_association" "function_nsg_assoc" {
  subnet_id                 = azurerm_subnet.function_app_subnet.id
  network_security_group_id = azurerm_network_security_group.function_nsg.id
}

# Associate NSG with Private Endpoint subnet
resource "azurerm_subnet_network_security_group_association" "private_endpoint_nsg_assoc" {
  subnet_id                 = azurerm_subnet.private_endpoint_subnet.id
  network_security_group_id = azurerm_network_security_group.private_endpoint_nsg.id
}
