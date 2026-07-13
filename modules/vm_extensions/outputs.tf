output "extension_ids" {
  description = "IDs of the created VM extensions, keyed by extension name"
  value       = { for name, ext in azurerm_virtual_machine_extension.this : name => ext.id }
}
