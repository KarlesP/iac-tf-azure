output "id" {
  description = "The ID of the App Service"
  value       = azurerm_windows_web_app.this.id
}

output "name" {
  description = "The name of the App Service"
  value       = azurerm_windows_web_app.this.name
}

output "default_hostname" {
  description = "The default hostname of the App Service"
  value       = azurerm_windows_web_app.this.default_hostname
}

output "outbound_ip_addresses" {
  description = "Outbound IP addresses of the App Service"
  value       = azurerm_windows_web_app.this.outbound_ip_addresses
}

output "service_plan_id" {
  description = "The ID of the App Service Plan"
  value       = azurerm_service_plan.this.id
}

output "principal_id" {
  description = "Principal ID of the system-assigned managed identity, if any"
  value       = try(azurerm_windows_web_app.this.identity[0].principal_id, null)
}

output "application_insights_connection_string" {
  description = "Connection string of the created Application Insights, if enabled"
  value       = var.enable_application_insights ? azurerm_application_insights.this[0].connection_string : null
  sensitive   = true
}
