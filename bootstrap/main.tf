# One-time client bootstrap (optional — everything here can also be done by
# hand or by an existing platform team):
#   - app registration + service principal, federated to your fork/clone
#     (OIDC — no client secret is ever created)
#   - Contributor on the target subscription
#   - hardened state storage (versioning + soft delete) for terraform state
#
# Run with an ADMIN identity (az login) able to create app registrations and
# role assignments. After apply, run preflight.sh/.ps1 to see your checklist.

provider "azurerm" {
  features {}
}

provider "azuread" {}

data "azurerm_client_config" "current" {}

locals {
  repo_slug = replace(var.github_repository, "/", "-")

  # main branch + one credential per environment
  federated_subjects = merge(
    { main = "repo:${var.github_repository}:ref:refs/heads/main" },
    { for e in var.environments : e => "repo:${var.github_repository}:environment:${e}" },
  )
}

resource "azuread_application" "this" {
  display_name = "github-${local.repo_slug}"
}

resource "azuread_service_principal" "this" {
  client_id = azuread_application.this.client_id
}

resource "azuread_application_federated_identity_credential" "this" {
  for_each = local.federated_subjects

  application_id = azuread_application.this.id
  display_name   = "gh-${each.key}"
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = each.value
  audiences      = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "contributor" {
  scope                = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.this.object_id
}

# --- Terraform state backend -------------------------------------------------

resource "azurerm_resource_group" "state" {
  name     = var.state_resource_group_name
  location = var.location
}

resource "azurerm_storage_account" "state" {
  name                            = var.state_storage_account_name
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  public_network_access_enabled   = true # the backend must be reachable from runners
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 14
    }
    container_delete_retention_policy {
      days = 14
    }
  }
}

resource "azurerm_storage_container" "state" {
  name               = var.state_container_name
  storage_account_id = azurerm_storage_account.state.id
}
