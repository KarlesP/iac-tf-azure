# Application Insights for lightweight telemetry
resource "azurerm_application_insights" "main" {
  count = var.enable_application_insights ? 1 : 0

  name                = "appi-${var.function_app_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  application_type    = "web"
  retention_in_days   = var.diagnostic_logs_retention_days

  tags = local.common_tags
}

# Role assignment for Function App to access storage with managed identity
resource "azurerm_role_assignment" "function_storage_blob" {
  count = var.enable_managed_identity ? 1 : 0

  scope                = azurerm_storage_account.function_storage.id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azurerm_linux_function_app.main.identity[0].principal_id
}

resource "azurerm_role_assignment" "function_storage_queue" {
  count = var.enable_managed_identity ? 1 : 0

  scope                = azurerm_storage_account.function_storage.id
  role_definition_name = "Storage Queue Data Contributor"
  principal_id         = azurerm_linux_function_app.main.identity[0].principal_id
}

resource "azurerm_role_assignment" "function_storage_table" {
  count = var.enable_managed_identity ? 1 : 0

  scope                = azurerm_storage_account.function_storage.id
  role_definition_name = "Storage Table Data Contributor"
  principal_id         = azurerm_linux_function_app.main.identity[0].principal_id
}
