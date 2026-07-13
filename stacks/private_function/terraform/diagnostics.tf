# Storage Lifecycle Management Policy for cost optimization
resource "azurerm_storage_management_policy" "function_storage_lifecycle" {
  count = var.storage_lifecycle_enabled ? 1 : 0

  storage_account_id = azurerm_storage_account.function_storage.id

  rule {
    name    = "moveToArchive"
    enabled = true

    filters {
      prefix_match = ["logs/"]
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than    = 7
        tier_to_archive_after_days_since_modification_greater_than = 30
        delete_after_days_since_modification_greater_than          = 90
      }

      snapshot {
        delete_after_days_since_creation_greater_than = 30
      }
    }
  }

  rule {
    name    = "deleteOldDeployments"
    enabled = true

    filters {
      prefix_match = ["deployments/"]
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = 30
      }
    }
  }
}

# Diagnostic settings for storage accounts
resource "azurerm_monitor_diagnostic_setting" "function_storage" {
  name                       = "diag-${var.storage_account_name}"
  target_resource_id         = "${azurerm_storage_account.function_storage.id}/blobServices/default"
  storage_account_id         = azurerm_storage_account.diagnostics.id

  enabled_log {
    category = "StorageRead"
  }

  enabled_log {
    category = "StorageWrite"
  }

  enabled_log {
    category = "StorageDelete"
  }

  metric {
    category = "Transaction"
  }

  metric {
    category = "Capacity"
    enabled  = false
  }
}

# Diagnostic settings for Function App
resource "azurerm_monitor_diagnostic_setting" "function_app" {
  name               = "diag-${var.function_app_name}"
  target_resource_id = azurerm_linux_function_app.main.id
  storage_account_id = azurerm_storage_account.diagnostics.id

  enabled_log {
    category = "FunctionAppLogs"
  }

  metric {
    category = "AllMetrics"
  }
}
