output "id" {
  description = "The ID of the SQL Server"
  value       = azurerm_mssql_server.this.id
}

output "name" {
  description = "The name of the SQL Server"
  value       = azurerm_mssql_server.this.name
}

output "fully_qualified_domain_name" {
  description = "The FQDN of the SQL Server"
  value       = azurerm_mssql_server.this.fully_qualified_domain_name
}

output "database_id" {
  description = "The ID of the database"
  value       = azurerm_mssql_database.this.id
}

output "database_name" {
  description = "The name of the database"
  value       = azurerm_mssql_database.this.name
}
