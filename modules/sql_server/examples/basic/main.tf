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
  name     = "rg-sql-example"
  location = "westeurope"
}

resource "random_password" "sql_admin" {
  length  = 24
  special = true
}

module "sql_server" {
  source = "../.."

  name                         = "sql-example-dev-001"
  location                     = azurerm_resource_group.example.location
  resource_group_name          = azurerm_resource_group.example.name
  administrator_login          = "sqladmin"
  administrator_login_password = random_password.sql_admin.result
  database_name                = "appdb"

  tags = {
    environment = "dev"
  }
}
