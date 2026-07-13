output "host_pool_id" {
  description = "ID of the AVD host pool"
  value       = azurerm_virtual_desktop_host_pool.this.id
}

output "application_group_id" {
  description = "ID of the AVD application group"
  value       = azurerm_virtual_desktop_application_group.this.id
}

output "registration_token" {
  description = "Registration token for session hosts"
  value       = azurerm_virtual_desktop_host_pool_registration_info.this.token
  sensitive   = true
}

output "vmss_id" {
  description = "ID of the session host VM Scale Set"
  value       = azurerm_windows_virtual_machine_scale_set.this.id
}
