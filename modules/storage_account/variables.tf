variable "name" {
  description = "The name of the storage account. Must be globally unique"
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
  description = "Whether the storage account is accessible from public networks"
  type        = bool
  default     = false
}

variable "allow_nested_items_to_be_public" {
  description = "Whether blobs or containers can opt into public access"
  type        = bool
  default     = false
}

variable "shared_access_key_enabled" {
  description = "Whether requests can be authorized with the account access key (Shared Key). Disabled requires AAD auth"
  type        = bool
  default     = false
}

variable "infrastructure_encryption_enabled" {
  description = "Whether infrastructure (double) encryption is enabled"
  type        = bool
  default     = true
}

variable "network_rules" {
  description = "Network rules for the storage account. Defaults to deny-all with AzureServices bypass"
  type = object({
    default_action             = optional(string, "Deny")
    bypass                     = optional(list(string), ["AzureServices"])
    ip_rules                   = optional(list(string), [])
    virtual_network_subnet_ids = optional(list(string), [])
  })
  default = {}
}

variable "immutability_policy" {
  description = "Optional immutability policy for the storage account"
  type = object({
    state                         = string
    allow_protected_append_writes = bool
    period_since_creation_in_days = number
  })
  default = null
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
