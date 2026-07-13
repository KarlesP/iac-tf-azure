output "id" {
  description = "The ID of the Static Web App"
  value       = azurerm_static_web_app.this.id
}

output "name" {
  description = "The name of the Static Web App"
  value       = azurerm_static_web_app.this.name
}

output "default_host_name" {
  description = "The default hostname of the Static Web App"
  value       = azurerm_static_web_app.this.default_host_name
}

output "api_key" {
  description = "The deployment API key of the Static Web App"
  value       = azurerm_static_web_app.this.api_key
  sensitive   = true
}

output "principal_id" {
  description = "Principal ID of the managed identity, if any"
  value       = try(azurerm_static_web_app.this.identity[0].principal_id, null)
}

output "custom_domain_validation_token" {
  description = "Validation token for the custom domain, if created"
  value       = try(azurerm_static_web_app_custom_domain.this[0].validation_token, null)
  sensitive   = true
}
