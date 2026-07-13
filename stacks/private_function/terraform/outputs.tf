output "function_app_name" {
  value       = azurerm_linux_function_app.main.name
  description = "Name of the Function App"
}

output "function_app_default_hostname" {
  value       = azurerm_linux_function_app.main.default_hostname
  description = "Default hostname of the Function App"
}

output "private_endpoint_ip" {
  value       = azurerm_private_endpoint.function_app_private_endpoint.private_service_connection[0].private_ip_address
  description = "Private IP address of the Function App private endpoint"
}

output "virtual_network_id" {
  value       = azurerm_virtual_network.function_vnet.id
  description = "ID of the Virtual Network"
}

output "function_subnet_id" {
  value       = azurerm_subnet.function_app_subnet.id
  description = "ID of the functions subnet"
}

output "private_endpoint_subnet_id" {
  value       = azurerm_subnet.private_endpoint_subnet.id
  description = "ID of the private endpoint subnet"
}

output "nat_gateway_public_ip_prefix" {
  value       = azurerm_public_ip_prefix.nat.ip_prefix
  description = "Public IP prefix range for NAT Gateway"
}

output "bastion_public_ip" {
  value       = azurerm_public_ip.bastion.ip_address
  description = "Public IP address of Azure Bastion"
}

output "jumpbox_vm_name" {
  value       = azurerm_windows_virtual_machine.jumpbox.name
  description = "Name of the jumpbox VM"
}

output "log_analytics_workspace_id" {
  value       = azurerm_log_analytics_workspace.function.id
  description = "ID of the Log Analytics workspace"
}

output "storage_account_names" {
  value = {
    function    = azurerm_storage_account.function_storage.name
    content     = azurerm_storage_account.function_content.name
    diagnostics = azurerm_storage_account.diagnostics.name
  }
  description = "Names of all storage accounts"
}