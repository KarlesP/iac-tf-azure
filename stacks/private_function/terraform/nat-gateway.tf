# Public IP Prefix for NAT Gateway
resource "azurerm_public_ip_prefix" "nat" {
  name                = "pip-prefix-nat-${var.function_app_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  prefix_length       = 28 # 16 IP addresses
  sku                 = "Standard"
  zones               = ["1"]
}

# Public IP for NAT Gateway
resource "azurerm_public_ip" "nat" {
  name                = "pip-nat-${var.function_app_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1"]
}

# NAT Gateway
resource "azurerm_nat_gateway" "function" {
  name                    = "nat-${var.function_app_name}"
  location                = azurerm_resource_group.function_app_rg.location
  resource_group_name     = azurerm_resource_group.function_app_rg.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
  zones                   = ["1"]
}

# Associate Public IP Prefix with NAT Gateway
resource "azurerm_nat_gateway_public_ip_prefix_association" "nat_prefix" {
  nat_gateway_id      = azurerm_nat_gateway.function.id
  public_ip_prefix_id = azurerm_public_ip_prefix.nat.id
}

# Associate Public IP with NAT Gateway
resource "azurerm_nat_gateway_public_ip_association" "nat_ip" {
  nat_gateway_id       = azurerm_nat_gateway.function.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

# Associate NAT Gateway with Function Subnet
resource "azurerm_subnet_nat_gateway_association" "function" {
  subnet_id      = azurerm_subnet.function_app_subnet.id
  nat_gateway_id = azurerm_nat_gateway.function.id
}
