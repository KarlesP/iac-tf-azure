subscription_id                = ""
location                       = "swedencentral"
resource_group_name            = "rg-func-private-demo"
function_app_name              = "func-private-http-demo"
service_plan_name              = "plan-func-premium-demo"
storage_account_name           = "stfuncprivdemo001"
vnet_name                      = "vnet-func-private"
function_subnet_name           = "function_subnet"
private_endpoint_subnet_name   = "private_endpoint_subnet"
vnet_address_space             = "10.0.0.0/24"
function_subnet_prefix         = "10.0.0.0/27"
private_endpoint_subnet_prefix = "10.0.0.32/27"
vm_admin_password              = "" # set via TF_VAR_vm_admin_password; old hardcoded value was exposed in git history — rotate it

# Function App Configuration
function_language         = "python"
function_language_version = "3.11"
function_memory_size_mb   = 4096
function_trigger_type     = "HTTP"
function_plan_sku         = "FC1"

# Tagging Strategy
environment  = "dev"
project_name = "azure-function-private"
cost_center  = "engineering"
owner        = "devops-team"

# Security & Optimization Features
enable_key_vault            = true
enable_managed_identity     = true
enable_deployment_slots     = false  # Enable for production
enable_application_insights = true
storage_lifecycle_enabled   = true
diagnostic_logs_retention_days = 30

# Cost Optimization - Disable expensive services
enable_bastion            = false  # ~$140/month - Azure Bastion for secure VM access
enable_jumpbox_vm         = false  # ~$70/month - Windows 10 jumpbox VM
enable_nat_gateway        = false  # ~$35/month - NAT Gateway for outbound connectivity
enable_log_analytics      = false  # ~$2.30/GB - Log Analytics workspace