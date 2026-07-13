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
  name     = "rg-app-example"
  location = "westeurope"
}

module "app_service" {
  source = "../.."

  name                = "app-example-dev-001"
  service_plan_name   = "asp-example-dev-001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name

  # Public app in this example; module default is private
  public_network_access_enabled = true

  tags = {
    environment = "dev"
  }
}
