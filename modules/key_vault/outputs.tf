output "id" {
  description = "The ID of the Key Vault"
  value       = azurerm_key_vault.this.id
}

output "name" {
  description = "The name of the Key Vault"
  value       = azurerm_key_vault.this.name
}

output "uri" {
  description = "The URI of the Key Vault"
  value       = azurerm_key_vault.this.vault_uri
}

output "tenant_id" {
  description = "The tenant ID of the Key Vault"
  value       = azurerm_key_vault.this.tenant_id
}

output "key_ids" {
  description = "IDs of the created keys, keyed by key name"
  value       = { for name, k in azurerm_key_vault_key.this : name => k.id }
}

output "key_versions" {
  description = "Versions of the created keys, keyed by key name"
  value       = { for name, k in azurerm_key_vault_key.this : name => k.version }
}
