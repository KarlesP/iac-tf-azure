output "client_id" {
  description = "App registration client ID — the AZURE_CLIENT_ID secret"
  value       = azuread_application.this.client_id
}

output "tenant_id" {
  description = "Tenant ID — the AZURE_TENANT_ID secret"
  value       = data.azurerm_client_config.current.tenant_id
}

output "subscription_id" {
  description = "Subscription ID — the AZURE_SUBSCRIPTION_ID secret"
  value       = data.azurerm_client_config.current.subscription_id
}

output "github_setup_commands" {
  description = "Paste-ready commands to finish wiring your repo"
  value       = <<-EOT
    gh secret set AZURE_CLIENT_ID --body "${azuread_application.this.client_id}"
    gh secret set AZURE_TENANT_ID --body "${data.azurerm_client_config.current.tenant_id}"
    gh secret set AZURE_SUBSCRIPTION_ID --body "${data.azurerm_client_config.current.subscription_id}"
    gh variable set STATE_RG --body "${azurerm_resource_group.state.name}"
    gh variable set TF_SA_NAME --body "${azurerm_storage_account.state.name}"
    gh variable set CONTAINER_NAME --body "${azurerm_storage_container.state.name}"
    gh variable set PRIMARY_LOCATION --body "${azurerm_resource_group.state.location}"
  EOT
}

output "next_steps" {
  description = "Remaining manual checkmarks"
  value = [
    "Run the github_setup_commands above (or set the secrets/variables in the repo UI)",
    "Create GitHub environments ${join(", ", var.environments)} under Settings -> Environments; add required reviewers on prod",
    "Run bootstrap/preflight.sh (or .ps1) to verify access level and check for policies",
    "Deploy: Actions -> 'E2E deploy with policy pre-flight' (plan first)",
  ]
}
