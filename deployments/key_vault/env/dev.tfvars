# Default variables — dev
name                = "kv-core-dev-001"
resource_group_name = "rg-keyvault-dev"
location            = "westeurope"

# Dev convenience: publicly reachable vault, purgeable on destroy
public_network_access_enabled = true
purge_protection_enabled      = false
network_acls = {
  default_action = "Allow"
}

tags = {
  environment = "dev"
  managed_by  = "terraform"
}
