# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "function" {
  name                = "log-${var.function_app_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}
