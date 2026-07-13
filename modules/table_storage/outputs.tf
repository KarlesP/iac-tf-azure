output "table_ids" {
  description = "IDs of the created tables, keyed by table name"
  value       = { for name, t in azurerm_storage_table.this : name => t.id }
}

output "table_names" {
  description = "Names of the created tables"
  value       = [for t in azurerm_storage_table.this : t.name]
}
