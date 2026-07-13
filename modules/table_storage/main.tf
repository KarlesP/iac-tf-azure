resource "azurerm_storage_table" "this" {
  for_each = toset(var.table_names)

  name                 = each.value
  storage_account_name = var.storage_account_name
}
