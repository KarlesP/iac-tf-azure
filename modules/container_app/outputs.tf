output "id" {
  description = "ID of the Container App"
  value       = azurerm_container_app.this.id
}

output "name" {
  description = "Name of the Container App"
  value       = azurerm_container_app.this.name
}

output "fqdn" {
  description = "FQDN of the Container App ingress"
  value       = azurerm_container_app.this.ingress[0].fqdn
}

output "environment_id" {
  description = "ID of the Container App Environment"
  value       = azurerm_container_app_environment.this.id
}
