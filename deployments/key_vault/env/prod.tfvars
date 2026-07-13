# Default variables — prod (module secure defaults: private, deny-all ACLs)
name                = "kv-core-prod-001"
resource_group_name = "rg-keyvault-prod"
location            = "westeurope"

tags = {
  environment = "prod"
  managed_by  = "terraform"
}
