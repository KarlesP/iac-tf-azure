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

data "azurerm_client_config" "current" {}

# Brownfield: pass the name of an existing resource group instead
resource "azurerm_resource_group" "example" {
  name     = "rg-kv-example"
  location = "westeurope"
}

module "key_vault" {
  source = "../.."

  name                = "kv-example-dev-001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  tenant_id           = data.azurerm_client_config.current.tenant_id

  tags = {
    environment = "dev"
    workload    = "example"
  }
}
