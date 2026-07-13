resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}
resource "azurerm_user_assigned_identity" "uami" {
  name                = var.uami_name
  resource_group_name = var.resource_group_name
  location            = var.location
  depends_on = [ azurerm_resource_group.rg ]
}

module "storageaccount" {
  source                  = "../../file_engine/terraform/modules/storageaccount"
  storage_account_name    = var.storage_account_name
  resource_group_name     = var.resource_group_name
  location                = var.location
  account_tier            = var.account_tier
  account_replication_type= var.account_replication_type
  min_tls_version         = var.min_tls_version
  allow_blob_public_access= var.allow_blob_public_access
  tags                    = var.tags
  depends_on = [ azurerm_resource_group.rg ]
}

module "blobcontainer" {
  source                             = "../../file_engine/terraform/modules/blobcontainer"
  container_name                     = var.blob_container_name
  storage_account_id                 = module.storageaccount.storage_account_id    
  container_access_type              = var.container_access_type
  storage_account_connection_string  = module.storageaccount.storage_account_connection_string
  depends_on = [ azurerm_resource_group.rg ]
}

module "self_hosted_runner_linux" {
  source                      = "../../customer-one/terraform/modules/compute_linux"
  count                       = var.number_of_vms
  vm_name                     = "${var.vm_name_prefix}-${count.index + 1}"
  rg-name                     = var.resource_group_name
  location                    = var.location
  nic_name                    = "linux-vm-nic-0${count.index + 1}"
  vm_os_admin_user            = var.admin_username
  vm_os_admin_pass            = var.admin_password
  vm_size                     = var.linux_vm_size
  mngmt-vnet                  = azurerm_virtual_network.vnet.name
  mngmt_vnet_address_space    = var.vnet_address_space 
  nsg_id                      = azurerm_network_security_group.linux-vm-nsg.id
  subnet_id                   = azapi_resource.vm_subnet.id
  primary_blob_endpoint       = module.storageaccount.primary_blob_endpoint
  cloud_init                  = local.cloud_init
  ip_config_name              = "ipconfig0${count.index + 1}"
  storage_os_disk_name        = "linuxosdisk${count.index + 1}"
  zone                        = count.index + 1
  msi_id                      = azurerm_user_assigned_identity.uami.id  
  nubmer_of_vms               = var.number_of_vms
}