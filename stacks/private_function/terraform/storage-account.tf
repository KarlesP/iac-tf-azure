# Storage Account for Function Runtime (AzureWebJobsStorage)
resource "azurerm_storage_account" "function_storage" {
  name                            = var.storage_account_name
  resource_group_name             = azurerm_resource_group.function_app_rg.name
  location                        = azurerm_resource_group.function_app_rg.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  # Network rules for security
  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [azurerm_subnet.function_app_subnet.id]
  }

  # Lifecycle management for cost optimization
  blob_properties {
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }

  tags = local.common_tags
}

# Storage Account for Function App Content (WEBSITE_CONTENTAZUREFILECONNECTIONSTRING)
resource "azurerm_storage_account" "function_content" {
  name                            = "${substr(var.storage_account_name, 0, 18)}content"
  resource_group_name             = azurerm_resource_group.function_app_rg.name
  location                        = azurerm_resource_group.function_app_rg.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
}

# Storage Account for VM Diagnostics
resource "azurerm_storage_account" "diagnostics" {
  name                            = "${substr(var.storage_account_name, 0, 18)}diag001"
  resource_group_name             = azurerm_resource_group.function_app_rg.name
  location                        = azurerm_resource_group.function_app_rg.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
}