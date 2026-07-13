resource "azurerm_mssql_managed_instance" "this" {
  name                         = var.name
  resource_group_name          = var.resource_group_name
  location                     = var.location
  subnet_id                    = var.subnet_id
  administrator_login          = var.administrator_login
  administrator_login_password = var.administrator_login_password
  license_type                 = var.license_type
  sku_name                     = var.sku_name
  vcores                       = var.vcores
  storage_size_in_gb           = var.storage_size_in_gb
  minimum_tls_version          = "1.2"
  public_data_endpoint_enabled = var.public_data_endpoint_enabled

  dynamic "identity" {
    for_each = var.identity_ids == null ? [{ type = "SystemAssigned", ids = null }] : [{ type = "UserAssigned", ids = var.identity_ids }]
    content {
      type         = identity.value.type
      identity_ids = identity.value.ids
    }
  }

  tags = var.tags
}

resource "azurerm_mssql_managed_database" "this" {
  for_each = toset(var.database_names)

  name                = each.value
  managed_instance_id = azurerm_mssql_managed_instance.this.id
}
