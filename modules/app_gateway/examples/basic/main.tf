terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "example" {
  name     = "rg-agw-example"
  location = "westeurope"
}

# Brownfield: replace vnet/subnet resources with data sources for existing network
resource "azurerm_virtual_network" "example" {
  name                = "vnet-agw-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.10.0.0/16"]
}

resource "azurerm_subnet" "example" {
  name                 = "snet-agw"
  resource_group_name  = azurerm_resource_group.example.name
  virtual_network_name = azurerm_virtual_network.example.name
  address_prefixes     = ["10.10.1.0/24"]
}

module "app_gateway" {
  source = "../.."

  name                = "agw-example-dev-001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  subnet_id           = azurerm_subnet.example.id
  private_ip_address  = "10.10.1.10"

  backend_address_pools = [
    { name = "backend-pool", fqdns = ["app.internal.example.com"] }
  ]

  tags = {
    environment = "dev"
  }
}
