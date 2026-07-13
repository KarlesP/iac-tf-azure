output "key_vault_id" {
  description = "ID of the deployed Key Vault"
  value       = module.key_vault.id
}

output "key_vault_uri" {
  description = "URI of the deployed Key Vault"
  value       = module.key_vault.uri
}
