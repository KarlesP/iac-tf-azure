terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = "~> 2.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.1.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
    backend "azurerm" {
      resource_group_name  = ""
      storage_account_name = ""
      container_name       = ""
      key                  = ""
      #use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  #inttrust subscription
  #subscription_id = "e1f95189-88e6-4f3c-84f3-db7e92a6ed0e"
  #This is because the newly created storaga accounts have disabled SAS and keys
  storage_use_azuread  = true
  # tenant_id       = data.azurerm_client_config.current.tenant_id
}

provider "azapi" {
  # Matches TF_VAR_subscription_id_identity in the pipeline
  #istomedica subsciption
  #subscription_id = "43504422-af56-463e-9f41-6e0bce1f1d2c"

  #subscription_id = "e1f95189-88e6-4f3c-84f3-db7e92a6ed0e"
  # tenant_id       = data.azurerm_client_config.current.tenant_id
}
