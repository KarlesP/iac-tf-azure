terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }

  # Intentionally no backend block: bootstrap runs once with local state
  # (there is no remote state before it). Everything created here lets the
  # real deployments use the azurerm backend afterwards.
}
