variable "name" {
  description = "Name of the App Service"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "service_plan_name" {
  description = "Name of the App Service Plan"
  type        = string
}

variable "service_plan_sku_name" {
  description = "The SKU for the plan (e.g. B1, P1v3)"
  type        = string
  default     = "B1"
}

variable "dotnet_version" {
  description = ".NET version for the application stack (e.g. 'v8.0')"
  type        = string
  default     = "v8.0"
}

variable "enable_application_insights" {
  description = "Whether to create Application Insights for the App Service"
  type        = bool
  default     = true
}

variable "application_insights_name" {
  description = "Name of the Application Insights resource. Defaults to '<name>-appi'"
  type        = string
  default     = null
}

variable "http2_enabled" {
  description = "Enable HTTP/2"
  type        = bool
  default     = true
}

variable "websockets_enabled" {
  description = "Enable WebSockets"
  type        = bool
  default     = false
}

variable "always_on" {
  description = "Keep the App Service always on"
  type        = bool
  default     = false
}

variable "min_tls_version" {
  description = "Minimum TLS version"
  type        = string
  default     = "1.2"
}

variable "https_only" {
  description = "Force HTTPS only"
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Whether the App Service is accessible from public networks"
  type        = bool
  default     = false
}

variable "identity_type" {
  description = "Managed identity type: 'SystemAssigned', 'UserAssigned', or 'SystemAssigned, UserAssigned'"
  type        = string
  default     = "SystemAssigned"
}

variable "identity_ids" {
  description = "User-assigned identity IDs (required when identity_type includes UserAssigned)"
  type        = list(string)
  default     = null
}

variable "key_vault_reference_identity_id" {
  description = "The identity ID used to resolve Key Vault references"
  type        = string
  default     = null
}

variable "app_settings" {
  description = "App settings key-value pairs"
  type        = map(string)
  default     = {}
}

variable "blob_log_sas_url" {
  description = "SAS URL for blob storage application logs. Null disables blob logging"
  type        = string
  default     = null
}

variable "log_retention_in_days" {
  description = "Retention period for blob logs in days"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
