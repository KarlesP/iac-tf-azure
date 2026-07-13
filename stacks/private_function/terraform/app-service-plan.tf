resource "azurerm_service_plan" "function_app_plan" {
  name                         = var.service_plan_name
  location                     = azurerm_resource_group.function_app_rg.location
  resource_group_name          = azurerm_resource_group.function_app_rg.name
  os_type                      = "Linux"
  sku_name                     = var.function_plan_sku
  maximum_elastic_worker_count = var.function_plan_sku == "FC1" ? null : (var.function_memory_size_mb >= 4096 ? 20 : 10)
}