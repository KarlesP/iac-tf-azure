variable "subscription_id" {
  description = "The subscription ID where the resources will be created."
  type        = string
}

variable "location" {
  description = "The Azure region where the resources will be deployed."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group."
  type        = string
}

variable "function_app_name" {
  description = "The name of the Azure Function App."
  type        = string
}

variable "service_plan_name" {
  description = "The name of the App Service Plan."
  type        = string
}

variable "storage_account_name" {
  description = "The name of the Azure Storage Account."
  type        = string
}

variable "vnet_name" {
  description = "The name of the Virtual Network."
  type        = string
}

variable "function_subnet_name" {
  description = "The name of the subnet for the Function App."
  type        = string
}

variable "private_endpoint_subnet_name" {
  description = "The name of the subnet for the Private Endpoint."
  type        = string
}

variable "vnet_address_space" {
  description = "The address space for the Virtual Network."
  type        = string
}

variable "function_subnet_prefix" {
  description = "The address prefix for the Function App subnet."
  type        = string
}

variable "private_endpoint_subnet_prefix" {
  description = "The address prefix for the Private Endpoint subnet."
  type        = string
}

variable "vm_admin_password" {
  description = "The admin password for the jumpbox VM."
  type        = string
  sensitive   = true
}

variable "function_language" {
  description = "The programming language for the Azure Function (e.g., python, dotnet, node, java)."
  type        = string
  default     = "python"
}

variable "function_language_version" {
  description = "The version of the programming language (e.g., 3.11 for Python, v8.0 for .NET)."
  type        = string
  default     = "3.11"
}

variable "function_memory_size_mb" {
  description = "The memory size in MB for the Function App (e.g., 2048, 4096)."
  type        = number
  default     = 4096
}

variable "function_trigger_type" {
  description = "The primary trigger type for the function (e.g., HTTP, Timer, Queue, Blob)."
  type        = string
  default     = "HTTP"
}

variable "function_plan_sku" {
  description = "The SKU for the Function App Service Plan (e.g., EP1, EP2, EP3 for Elastic Premium, FC1 for Flex Consumption, Y1 for Consumption)."
  type        = string
  default     = "EP1"
}

# Tagging Strategy
variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name for resource tagging."
  type        = string
  default     = "azure-function-private"
}

variable "cost_center" {
  description = "Cost center for billing and chargeback."
  type        = string
  default     = "engineering"
}

variable "owner" {
  description = "Owner email or team name."
  type        = string
  default     = "devops-team"
}

# Key Vault Configuration
variable "enable_key_vault" {
  description = "Enable Azure Key Vault for secrets management."
  type        = bool
  default     = true
}

variable "key_vault_name" {
  description = "Name of the Azure Key Vault."
  type        = string
  default     = ""
}

# Optimization Features
variable "enable_managed_identity" {
  description = "Enable system-assigned managed identity for Function App."
  type        = bool
  default     = true
}

variable "enable_deployment_slots" {
  description = "Enable staging deployment slot for zero-downtime deployments."
  type        = bool
  default     = false
}

variable "enable_application_insights" {
  description = "Enable Application Insights for lightweight telemetry."
  type        = bool
  default     = true
}

variable "storage_lifecycle_enabled" {
  description = "Enable lifecycle management for storage accounts."
  type        = bool
  default     = true
}

variable "diagnostic_logs_retention_days" {
  description = "Number of days to retain diagnostic logs."
  type        = number
  default     = 30
}