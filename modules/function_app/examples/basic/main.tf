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
  name     = "rg-func-example"
  location = "westeurope"
}

module "storage_account" {
  source = "../../../storage_account"

  name                = "stfuncexample001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name

  tags = {
    environment = "dev"
  }
}

module "function_app" {
  source = "../.."

  name                 = "func-example-dev-001"
  location             = azurerm_resource_group.example.location
  resource_group_name  = azurerm_resource_group.example.name
  storage_account_name = module.storage_account.name

  public_network_access_enabled = true

  tags = {
    environment = "dev"
  }
}
