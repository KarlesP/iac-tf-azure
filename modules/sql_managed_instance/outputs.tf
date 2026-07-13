output "id" {
  description = "The ID of the SQL Managed Instance"
  value       = azurerm_mssql_managed_instance.this.id
}

output "name" {
  description = "The name of the SQL Managed Instance"
  value       = azurerm_mssql_managed_instance.this.name
}

output "fqdn" {
  description = "The fully qualified domain name of the SQL Managed Instance"
  value       = azurerm_mssql_managed_instance.this.fqdn
}

output "database_ids" {
  description = "IDs of the managed databases, keyed by database name"
  value       = { for name, db in azurerm_mssql_managed_database.this : name => db.id }
}

output "principal_id" {
  description = "Principal ID of the system-assigned identity, if any"
  value       = try(azurerm_mssql_managed_instance.this.identity[0].principal_id, null)
}
