variable "name" {
  description = "Name of the Function App"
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

variable "os_type" {
  description = "Operating system type: Windows or Linux"
  type        = string
  default     = "Windows"

  validation {
    condition     = contains(["Windows", "Linux"], var.os_type)
    error_message = "os_type must be 'Windows' or 'Linux'."
  }
}

variable "service_plan_id" {
  description = "ID of an existing App Service Plan. Null creates one"
  type        = string
  default     = null
}

variable "service_plan_name" {
  description = "Name for the created plan when service_plan_id is null. Defaults to '<name>-asp'"
  type        = string
  default     = null
}

variable "sku_name" {
  description = "SKU for the created plan (e.g. Y1 consumption, B1, EP1)"
  type        = string
  default     = "Y1"
}

variable "storage_account_name" {
  description = "Name of the storage account backing the Function App"
  type        = string
}

variable "storage_uses_managed_identity" {
  description = "Whether the Function App accesses its storage with its managed identity instead of a key"
  type        = bool
  default     = true
}

variable "enable_application_insights" {
  description = "Whether to create Application Insights"
  type        = bool
  default     = true
}

variable "application_insights_name" {
  description = "Name of the Application Insights resource. Defaults to '<name>-appi'"
  type        = string
  default     = null
}

variable "runtime" {
  description = "Runtime stack. dotnet_version applies to both OS types; the rest are Linux-only"
  type = object({
    dotnet_version     = optional(string)
    node_version       = optional(string)
    python_version     = optional(string)
    java_version       = optional(string)
    use_custom_runtime = optional(bool)
  })
  default = { dotnet_version = "v8.0" }
}

variable "use_32_bit_worker" {
  description = "Use a 32-bit worker process (Windows only)"
  type        = bool
  default     = false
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

variable "min_tls_version" {
  description = "Minimum TLS version for the app and SCM site"
  type        = string
  default     = "1.2"
}

variable "https_only" {
  description = "Force HTTPS only"
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Whether the Function App is accessible from public networks"
  type        = bool
  default     = false
}

variable "identity_type" {
  description = "Managed identity type"
  type        = string
  default     = "SystemAssigned"
}

variable "identity_ids" {
  description = "User-assigned identity IDs (when identity_type includes UserAssigned)"
  type        = list(string)
  default     = null
}

variable "app_settings" {
  description = "App settings key-value pairs"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
