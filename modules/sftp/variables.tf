variable "name" {
  description = "The name of the SFTP-enabled storage account. Must be globally unique"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account name must be 3-24 lowercase letters and numbers."
  }
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the storage account"
  type        = string
}

variable "location" {
  description = "The Azure region where the storage account will be created"
  type        = string
}

variable "account_tier" {
  description = "The tier of the storage account"
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "The replication type of the storage account"
  type        = string
  default     = "LRS"
}

variable "min_tls_version" {
  description = "The minimum TLS version permitted on requests to storage"
  type        = string
  default     = "TLS1_2"
}

variable "public_network_access_enabled" {
  description = "Whether the storage account is accessible from public networks. SFTP clients outside allowed networks need this plus an ip_rules entry"
  type        = bool
  default     = false
}

variable "shared_access_key_enabled" {
  description = "Whether Shared Key authorization is permitted. SFTP itself authenticates with local users, not account keys"
  type        = bool
  default     = false
}

variable "allowed_ip_rules" {
  description = "IP ranges (CIDR) allowed through the storage firewall"
  type        = list(string)
  default     = []
}

variable "allowed_subnet_ids" {
  description = "Subnet IDs allowed through the storage firewall"
  type        = list(string)
  default     = []
}

variable "log_analytics_workspace_id" {
  description = "ID of an existing Log Analytics workspace for blob diagnostics. Null disables diagnostics"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
