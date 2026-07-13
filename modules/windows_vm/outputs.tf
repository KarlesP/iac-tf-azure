output "id" {
  description = "ID of the virtual machine"
  value       = azurerm_windows_virtual_machine.this.id
}

output "name" {
  description = "Name of the virtual machine"
  value       = azurerm_windows_virtual_machine.this.name
}

output "nic_id" {
  description = "ID of the network interface"
  value       = azurerm_network_interface.this.id
}

output "private_ip_address" {
  description = "Primary private IP address of the VM"
  value       = azurerm_network_interface.this.private_ip_address
}
