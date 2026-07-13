# One CustomScript extension per entry; caller supplies script content
# (e.g. file("scripts/setup.ps1")), keeping scripts out of the module.
resource "azurerm_virtual_machine_extension" "this" {
  for_each = var.scripts

  name                 = each.key
  virtual_machine_id   = var.virtual_machine_id
  publisher            = var.publisher
  type                 = var.type
  type_handler_version = var.type_handler_version

  settings = jsonencode({
    commandToExecute = "powershell -ExecutionPolicy Unrestricted -Command \"${replace(each.value, "\"", "\\\"")}\""
  })

  tags = var.tags
}
