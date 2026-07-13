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
  name     = "rg-aca-example"
  location = "westeurope"
}

module "container_app" {
  source = "../.."

  name                = "ca-example-dev-001"
  environment_name    = "cae-example-dev-001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name

  container_name           = "app"
  image                    = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
  target_port              = 80
  external_ingress_enabled = true

  tags = {
    environment = "dev"
  }
}
