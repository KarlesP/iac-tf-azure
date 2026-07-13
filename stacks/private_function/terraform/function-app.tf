resource "azurerm_linux_function_app" "main" {
  name                = var.function_app_name
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name

  service_plan_id = azurerm_service_plan.function_app_plan.id

  # Use managed identity instead of access key when enabled
  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = var.enable_managed_identity ? null : azurerm_storage_account.function_storage.primary_access_key
  storage_uses_managed_identity = var.enable_managed_identity

  https_only                    = true
  public_network_access_enabled = false

  # System-assigned managed identity
  dynamic "identity" {
    for_each = var.enable_managed_identity ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }

  site_config {
    always_on                 = true
    minimum_tls_version       = "1.2"
    ftps_state                = "Disabled"
    vnet_route_all_enabled    = true
    health_check_path         = "/api/health"
    health_check_eviction_time_in_min = 2

    application_stack {
      python_version = var.function_language_version
    }

    # Application Insights integration
    dynamic "application_insights_connection_string" {
      for_each = var.enable_application_insights ? [1] : []
      content {
        value = azurerm_application_insights.main[0].connection_string
      }
    }
  }

  app_settings = merge(
    {
      "WEBSITE_RUN_FROM_PACKAGE"    = "1"
      "WEBSITE_VNET_ROUTE_ALL"      = "1"
      "FUNCTIONS_EXTENSION_VERSION" = "~4"
      "FUNCTIONS_WORKER_RUNTIME"    = var.function_language
      "WEBSITE_CONTENTSHARE"        = var.function_app_name
      "AzureWebJobsFeatureFlags"    = "EnableWorkerIndexing"
      "WEBSITE_CONTENTOVERVNET"     = "1"
    },
    var.enable_key_vault ? {
      "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.main[0].vault_uri}secrets/storage-account-primary-key/)" = ""
    } : {},
    var.enable_application_insights ? {
      "APPINSIGHTS_INSTRUMENTATIONKEY" = azurerm_application_insights.main[0].instrumentation_key
      "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.main[0].connection_string
    } : {}
  )

  tags = local.common_tags

  lifecycle {
    ignore_changes = [
      tags["CreatedDate"],
    ]
  }
}

# Staging deployment slot for zero-downtime deployments
resource "azurerm_linux_function_app_slot" "staging" {
  count = var.enable_deployment_slots ? 1 : 0

  name            = "staging"
  function_app_id = azurerm_linux_function_app.main.id

  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = var.enable_managed_identity ? null : azurerm_storage_account.function_storage.primary_access_key
  storage_uses_managed_identity = var.enable_managed_identity

  https_only = true

  dynamic "identity" {
    for_each = var.enable_managed_identity ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }

  site_config {
    always_on                 = true
    minimum_tls_version       = "1.2"
    ftps_state                = "Disabled"
    vnet_route_all_enabled    = true

    application_stack {
      python_version = var.function_language_version
    }
  }

  app_settings = azurerm_linux_function_app.main.app_settings

  tags = local.common_tags
}