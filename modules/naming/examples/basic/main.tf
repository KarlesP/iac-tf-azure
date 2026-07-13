terraform {
  required_version = ">= 1.9"
}

module "naming" {
  source = "../.."

  workload    = "payroll"
  environment = "dev"
  location    = "westeurope"
}

# kv-payroll-dev-weu-001, stpayrolldevweu001, rg-payroll-dev-weu-001 ...
output "example_names" {
  value = {
    key_vault       = module.naming.names.key_vault
    storage_account = module.naming.names.storage_account
    resource_group  = module.naming.names.resource_group
  }
}
