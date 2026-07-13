resource "azurerm_virtual_network" "function_vnet" {
  name                = var.vnet_name
  address_space       = [var.vnet_address_space]
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
}

resource "azurerm_subnet" "function_app_subnet" {
  name                 = var.function_subnet_name
  resource_group_name  = azurerm_resource_group.function_app_rg.name
  virtual_network_name = azurerm_virtual_network.function_vnet.name
  address_prefixes     = [var.function_subnet_prefix]

  delegation {
    name = "function-delegation"

    service_delegation {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action",
      ]
    }
  }
}

resource "azurerm_subnet" "private_endpoint_subnet" {
  name                 = var.private_endpoint_subnet_name
  resource_group_name  = azurerm_resource_group.function_app_rg.name
  virtual_network_name = azurerm_virtual_network.function_vnet.name
  address_prefixes     = [var.private_endpoint_subnet_prefix]
}

# Subnet for Jumpbox VM
resource "azurerm_subnet" "vm_subnet" {
  name                 = "snet-jumpbox"
  resource_group_name  = azurerm_resource_group.function_app_rg.name
  virtual_network_name = azurerm_virtual_network.function_vnet.name
  address_prefixes     = ["10.0.0.64/27"]
}

# Subnet for Azure Bastion
resource "azurerm_subnet" "bastion_subnet" {
  name                 = "AzureBastionSubnet" # Name must be exactly this
  resource_group_name  = azurerm_resource_group.function_app_rg.name
  virtual_network_name = azurerm_virtual_network.function_vnet.name
  address_prefixes     = ["10.0.0.96/27"]
}