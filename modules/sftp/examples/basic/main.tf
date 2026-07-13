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
  name     = "rg-sftp-example"
  location = "westeurope"
}

module "sftp" {
  source = "../.."

  name                = "stsftpexample001"
  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name

  public_network_access_enabled = true
  allowed_ip_rules              = ["203.0.113.5/32"]

  tags = {
    environment = "dev"
  }
}
