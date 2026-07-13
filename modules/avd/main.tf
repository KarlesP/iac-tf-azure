resource "azurerm_virtual_desktop_host_pool" "this" {
  name                = var.host_pool_name
  location            = var.location
  resource_group_name = var.resource_group_name

  type                     = var.host_pool_type
  load_balancer_type       = var.load_balancer_type
  validate_environment     = var.validate_environment
  maximum_sessions_allowed = var.host_pool_type == "Pooled" ? var.maximum_sessions : null
  custom_rdp_properties    = var.custom_rdp_properties

  tags = var.tags
}

resource "azurerm_virtual_desktop_application_group" "this" {
  name                = var.application_group_name
  location            = var.location
  resource_group_name = var.resource_group_name

  type         = var.application_group_type
  host_pool_id = azurerm_virtual_desktop_host_pool.this.id

  tags = var.tags
}

resource "azurerm_virtual_desktop_host_pool_registration_info" "this" {
  hostpool_id     = azurerm_virtual_desktop_host_pool.this.id
  expiration_date = coalesce(var.registration_expiration_date, timeadd(plantimestamp(), "48h"))
}

resource "azurerm_windows_virtual_machine_scale_set" "this" {
  name                = var.vmss_name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku            = var.vm_size
  instances      = var.instance_count
  admin_username = var.admin_username
  admin_password = var.admin_password
  upgrade_mode   = var.upgrade_mode

  source_image_reference {
    publisher = var.image.publisher
    offer     = var.image.offer
    sku       = var.image.sku
    version   = var.image.version
  }

  os_disk {
    caching              = var.os_disk_caching
    storage_account_type = var.os_disk_type
  }

  network_interface {
    name    = "nic"
    primary = true

    ip_configuration {
      name      = "ipconfig"
      primary   = true
      subnet_id = var.subnet_id
    }
  }

  # Registration + domain-join script. Command carries the registration token
  # and domain credentials, so it goes in protected_settings.
  dynamic "extension" {
    for_each = var.domain_join == null ? [] : [var.domain_join]
    content {
      name                 = "register-and-join"
      publisher            = "Microsoft.Compute"
      type                 = "CustomScriptExtension"
      type_handler_version = "1.10"

      settings = jsonencode({
        fileUris = extension.value.script_file_uris
      })

      protected_settings = jsonencode({
        commandToExecute = format(
          "powershell -ExecutionPolicy Unrestricted -File %s -RegistrationToken '%s' -DomainName '%s' -DomainJoinUser '%s' -DomainJoinPassword '%s'",
          basename(extension.value.script_file_uris[0]),
          azurerm_virtual_desktop_host_pool_registration_info.this.token,
          extension.value.domain_name,
          extension.value.username,
          extension.value.password
        )
      })
    }
  }

  tags = var.tags
}
