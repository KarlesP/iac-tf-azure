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
  name     = "rg-cosmos-example"
  location = "westeurope"
}

module "cosmosdb" {
  source = "../.."

  name                = "cosmos-example-dev-001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  database_name       = "appdb"

  tags = {
    environment = "dev"
  }
}
