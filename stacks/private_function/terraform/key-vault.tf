locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    CostCenter  = var.cost_center
    Owner       = var.owner
    ManagedBy   = "Terraform"
    Repository  = "github.com/inTTrust-Cloud/devsecops"
  }
}

# Azure Key Vault for secrets management
resource "azurerm_key_vault" "main" {
  count = var.enable_key_vault ? 1 : 0

  name                = var.key_vault_name != "" ? var.key_vault_name : "kv-${var.function_app_name}"
  location            = azurerm_resource_group.function_app_rg.location
  resource_group_name = azurerm_resource_group.function_app_rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  soft_delete_retention_days = 7
  purge_protection_enabled   = false # Set to true for production

  network_acls {
    bypass                     = "AzureServices"
    default_action             = "Deny"
    ip_rules                   = []
    virtual_network_subnet_ids = [azurerm_subnet.function_app_subnet.id]
  }

  tags = local.common_tags
}

# Key Vault Access Policy for Terraform Service Principal
resource "azurerm_key_vault_access_policy" "terraform" {
  count = var.enable_key_vault ? 1 : 0

  key_vault_id = azurerm_key_vault.main[0].id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = [
    "Get", "List", "Set", "Delete", "Recover", "Backup", "Restore", "Purge"
  ]

  certificate_permissions = [
    "Get", "List", "Create", "Delete"
  ]
}

# Key Vault Access Policy for Function App Managed Identity
resource "azurerm_key_vault_access_policy" "function_app" {
  count = var.enable_key_vault && var.enable_managed_identity ? 1 : 0

  key_vault_id = azurerm_key_vault.main[0].id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_function_app.main.identity[0].principal_id

  secret_permissions = [
    "Get", "List"
  ]
}

# Store VM admin password in Key Vault (if VM is enabled)
resource "azurerm_key_vault_secret" "vm_password" {
  count = var.enable_key_vault && var.enable_jumpbox_vm ? 1 : 0

  name         = "vm-admin-password"
  value        = var.vm_admin_password
  key_vault_id = azurerm_key_vault.main[0].id

  depends_on = [azurerm_key_vault_access_policy.terraform]

  tags = local.common_tags
}

# Store storage account keys in Key Vault
resource "azurerm_key_vault_secret" "storage_account_key" {
  count = var.enable_key_vault ? 1 : 0

  name         = "storage-account-primary-key"
  value        = azurerm_storage_account.function_storage.primary_access_key
  key_vault_id = azurerm_key_vault.main[0].id

  depends_on = [azurerm_key_vault_access_policy.terraform]

  tags = local.common_tags
}

# Data source for current client configuration
data "azurerm_client_config" "current" {}
