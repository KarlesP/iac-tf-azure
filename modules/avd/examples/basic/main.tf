terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "example" {
  name     = "rg-avd-example"
  location = "westeurope"
}

resource "azurerm_virtual_network" "example" {
  name                = "vnet-avd-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  address_space       = ["10.50.0.0/16"]
}

resource "azurerm_subnet" "example" {
  name                 = "snet-avd"
  resource_group_name  = azurerm_resource_group.example.name
  virtual_network_name = azurerm_virtual_network.example.name
  address_prefixes     = ["10.50.1.0/24"]
}

resource "random_password" "avd_admin" {
  length  = 24
  special = true
}

module "avd" {
  source = "../.."

  host_pool_name      = "hp-example-dev-001"
  vmss_name           = "vmss-avd-example"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  subnet_id           = azurerm_subnet.example.id
  admin_username      = "avdadmin"
  admin_password      = random_password.avd_admin.result

  tags = {
    environment = "dev"
  }
}
