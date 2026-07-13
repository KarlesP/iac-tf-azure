# Private Endpoints for Function Storage Account (blob, file, queue, table)
resource "azurerm_private_endpoint" "function_storage_blob" {
  name                = "pe-${var.storage_account_name}-blob"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "pe-conn-${var.storage_account_name}-blob"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["blob"]
  }

  private_dns_zone_group {
    name                 = "dzg-${var.storage_account_name}-blob"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }
}

resource "azurerm_private_endpoint" "function_storage_file" {
  name                = "pe-${var.storage_account_name}-file"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "pe-conn-${var.storage_account_name}-file"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["file"]
  }

  private_dns_zone_group {
    name                 = "dzg-${var.storage_account_name}-file"
    private_dns_zone_ids = [azurerm_private_dns_zone.file.id]
  }
}

resource "azurerm_private_endpoint" "function_storage_queue" {
  name                = "pe-${var.storage_account_name}-queue"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "pe-conn-${var.storage_account_name}-queue"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["queue"]
  }

  private_dns_zone_group {
    name                 = "dzg-${var.storage_account_name}-queue"
    private_dns_zone_ids = [azurerm_private_dns_zone.queue.id]
  }
}

resource "azurerm_private_endpoint" "function_storage_table" {
  name                = "pe-${var.storage_account_name}-table"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "pe-conn-${var.storage_account_name}-table"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.function_storage.id
    subresource_names              = ["table"]
  }

  private_dns_zone_group {
    name                 = "dzg-${var.storage_account_name}-table"
    private_dns_zone_ids = [azurerm_private_dns_zone.table.id]
  }
}

# Private Endpoint for Content Storage Account (file only)
resource "azurerm_private_endpoint" "content_storage_file" {
  name                = "pe-content-file"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "pe-conn-content-file"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.function_content.id
    subresource_names              = ["file"]
  }

  private_dns_zone_group {
    name                 = "dzg-content-file"
    private_dns_zone_ids = [azurerm_private_dns_zone.file.id]
  }
}

# Private Endpoint for Diagnostics Storage Account (blob only)
resource "azurerm_private_endpoint" "diagnostics_storage_blob" {
  name                = "pe-diagnostics-blob"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  subnet_id           = azurerm_subnet.private_endpoint_subnet.id

  private_service_connection {
    name                           = "pe-conn-diagnostics-blob"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.diagnostics.id
    subresource_names              = ["blob"]
  }

  private_dns_zone_group {
    name                 = "dzg-diagnostics-blob"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }
}
