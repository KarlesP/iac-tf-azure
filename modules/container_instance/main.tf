resource "azurerm_container_group" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.os_type
  restart_policy      = var.restart_policy
  ip_address_type     = var.ip_address_type

  # Private: pass the ID of an existing subnet delegated to
  # Microsoft.ContainerInstance/containerGroups
  subnet_ids = var.subnet_id == null ? null : [var.subnet_id]

  dns_name_label = var.ip_address_type == "Public" ? var.dns_name_label : null

  dynamic "identity" {
    for_each = var.identity_ids == null ? [] : [1]
    content {
      type         = "UserAssigned"
      identity_ids = var.identity_ids
    }
  }

  container {
    name   = var.container_name
    image  = var.image
    cpu    = var.cpu
    memory = var.memory_gb

    ports {
      port     = var.port
      protocol = var.protocol
    }

    environment_variables = var.environment_variables
  }

  dynamic "image_registry_credential" {
    for_each = var.registry_server == null ? [] : [1]
    content {
      server                    = var.registry_server
      user_assigned_identity_id = var.identity_ids[0]
    }
  }

  tags = var.tags
}
