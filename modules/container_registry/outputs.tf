output "id" {
  description = "ID of the Container Registry"
  value       = azurerm_container_registry.this.id
}

output "name" {
  description = "Name of the Container Registry"
  value       = azurerm_container_registry.this.name
}

output "login_server" {
  description = "Login server of the Container Registry"
  value       = azurerm_container_registry.this.login_server
}

output "principal_id" {
  description = "Principal ID of the system-assigned identity, if any"
  value       = try(azurerm_container_registry.this.identity[0].principal_id, null)
}
