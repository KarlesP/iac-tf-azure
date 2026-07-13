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
  name     = "rg-aci-example"
  location = "westeurope"
}

module "container_instance" {
  source = "../.."

  name                = "ci-example-dev-001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name

  container_name  = "app"
  image           = "mcr.microsoft.com/azuredocs/aci-helloworld:latest"
  ip_address_type = "Public"
  dns_name_label  = "ci-example-dev-001"

  tags = {
    environment = "dev"
  }
}
