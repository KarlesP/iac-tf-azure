output "id" {
  description = "ID of the Cosmos DB account"
  value       = azurerm_cosmosdb_account.this.id
}

output "name" {
  description = "Cosmos DB account name"
  value       = azurerm_cosmosdb_account.this.name
}

output "endpoint" {
  description = "Cosmos DB account endpoint URI"
  value       = azurerm_cosmosdb_account.this.endpoint
}

output "database_id" {
  description = "ID of the SQL database"
  value       = azurerm_cosmosdb_sql_database.this.id
}

output "private_endpoint_id" {
  description = "ID of the private endpoint, if created"
  value       = try(azurerm_private_endpoint.this[0].id, null)
}
