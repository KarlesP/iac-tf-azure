resource "azurerm_container_registry" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = var.sku
  admin_enabled                 = var.admin_enabled
  public_network_access_enabled = var.public_network_access_enabled

  # Premium SKU only
  dynamic "network_rule_set" {
    for_each = length(var.allowed_ip_ranges) == 0 ? [] : [1]
    content {
      default_action = "Deny"
      dynamic "ip_rule" {
        for_each = var.allowed_ip_ranges
        content {
          action   = "Allow"
          ip_range = ip_rule.value
        }
      }
    }
  }

  dynamic "identity" {
    for_each = var.identity_ids == null ? [{ type = "SystemAssigned", ids = null }] : [{ type = "UserAssigned", ids = var.identity_ids }]
    content {
      type         = identity.value.type
      identity_ids = identity.value.ids
    }
  }

  tags = var.tags
}
