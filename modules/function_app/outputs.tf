locals {
  app = var.os_type == "Windows" ? azurerm_windows_function_app.this : azurerm_linux_function_app.this
}

output "id" {
  description = "The ID of the Function App"
  value       = local.app[0].id
}

output "name" {
  description = "The name of the Function App"
  value       = local.app[0].name
}

output "default_hostname" {
  description = "The default hostname of the Function App"
  value       = local.app[0].default_hostname
}

output "principal_id" {
  description = "Principal ID of the system-assigned managed identity, if any"
  value       = try(local.app[0].identity[0].principal_id, null)
}

output "service_plan_id" {
  description = "ID of the App Service Plan in use"
  value       = var.service_plan_id != null ? var.service_plan_id : azurerm_service_plan.this[0].id
}

output "application_insights_connection_string" {
  description = "Connection string of the created Application Insights, if enabled"
  value       = var.enable_application_insights ? azurerm_application_insights.this[0].connection_string : null
  sensitive   = true
}
