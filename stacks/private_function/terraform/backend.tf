# Remote State Configuration for Azure Storage Backend
# Uncomment and configure after initial deployment

# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-terraform-state"
#     storage_account_name = "sttfstate<uniqueid>"
#     container_name       = "tfstate"
#     key                  = "azure-function-private.terraform.tfstate"
#   }
# }

# To enable remote state:
# 1. Create a separate resource group for Terraform state: az group create --name rg-terraform-state --location swedencentral
# 2. Create a storage account: az storage account create --name sttfstate<uniqueid> --resource-group rg-terraform-state --sku Standard_LRS
# 3. Create a container: az storage container create --name tfstate --account-name sttfstate<uniqueid>
# 4. Uncomment the backend block above
# 5. Run: terraform init -migrate-state
