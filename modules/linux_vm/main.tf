resource "azurerm_network_interface" "this" {
  name                = "${var.name}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.public_ip_id
  }

  tags = var.tags
}

resource "azurerm_network_interface_security_group_association" "this" {
  count = var.nsg_id == null ? 0 : 1

  network_interface_id      = azurerm_network_interface.this.id
  network_security_group_id = var.nsg_id
}

resource "azurerm_linux_virtual_machine" "this" {
  name                  = var.name
  location              = var.location
  resource_group_name   = var.resource_group_name
  network_interface_ids = [azurerm_network_interface.this.id]
  size                  = var.size
  computer_name         = var.name
  admin_username        = var.admin_username
  provision_vm_agent    = true

  # SSH key auth preferred; password only when no key is given
  admin_password                  = var.admin_ssh_public_key == null ? var.admin_password : null
  disable_password_authentication = var.admin_ssh_public_key != null

  dynamic "admin_ssh_key" {
    for_each = var.admin_ssh_public_key == null ? [] : [1]
    content {
      username   = var.admin_username
      public_key = var.admin_ssh_public_key
    }
  }

  source_image_reference {
    publisher = var.image.publisher
    offer     = var.image.offer
    sku       = var.image.sku
    version   = var.image.version
  }

  os_disk {
    name                 = "${var.name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_type
  }

  tags = var.tags
}
