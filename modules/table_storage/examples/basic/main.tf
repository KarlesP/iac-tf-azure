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
  name     = "rg-table-example"
  location = "westeurope"
}

module "storage_account" {
  source = "../../../storage_account"

  name                = "sttableexample001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name

  # Table API needs Shared Key auth in most tooling; explicit caller choice
  shared_access_key_enabled = true

  tags = {
    environment = "dev"
  }
}

module "table_storage" {
  source = "../.."

  storage_account_name = module.storage_account.name
  table_names          = ["appTable"]
}
