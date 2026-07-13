variable "name" {
  description = "The name of the Key Vault"
  type        = string

  validation {
    condition     = length(var.name) >= 3 && length(var.name) <= 24
    error_message = "Key Vault name must be between 3 and 24 characters."
  }
}

variable "location" {
  description = "The Azure region where the Key Vault will be created"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "tenant_id" {
  description = "The Tenant ID for the Key Vault"
  type        = string
}

variable "sku_name" {
  description = "The SKU of the Key Vault. Possible values are 'standard' and 'premium'"
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "SKU must be 'standard' or 'premium'."
  }
}

variable "enabled_for_disk_encryption" {
  description = "Whether Azure Disk Encryption is permitted to retrieve secrets from the vault and unwrap keys"
  type        = bool
  default     = false
}

variable "enabled_for_deployment" {
  description = "Whether Azure Virtual Machines are permitted to retrieve certificates stored as secrets"
  type        = bool
  default     = false
}

variable "enabled_for_template_deployment" {
  description = "Whether Azure Resource Manager is permitted to retrieve secrets from the key vault"
  type        = bool
  default     = false
}

variable "rbac_authorization_enabled" {
  description = "Whether the Key Vault uses Role Based Access Control (RBAC) for authorization"
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Whether the Key Vault is accessible from public networks"
  type        = bool
  default     = false
}

variable "purge_protection_enabled" {
  description = "Whether Purge Protection is enabled. Cannot be disabled once enabled"
  type        = bool
  default     = true
}

variable "soft_delete_retention_days" {
  description = "The number of days that items should be retained once soft-deleted"
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "Soft delete retention days must be between 7 and 90."
  }
}

variable "network_acls" {
  description = "Network ACLs for the Key Vault. Defaults to deny-all with AzureServices bypass"
  type = object({
    default_action             = optional(string, "Deny")
    bypass                     = optional(string, "AzureServices")
    ip_rules                   = optional(list(string), [])
    virtual_network_subnet_ids = optional(list(string), [])
  })
  default = {}
}

variable "access_policies" {
  description = "Access policies for the Key Vault (used only when RBAC is disabled)"
  type = map(object({
    tenant_id               = string
    object_id               = string
    key_permissions         = optional(list(string), [])
    secret_permissions      = optional(list(string), [])
    certificate_permissions = optional(list(string), [])
    storage_permissions     = optional(list(string), [])
  }))
  default = {}
}

variable "keys" {
  description = "Keys to create in the Key Vault, keyed by key name"
  type = map(object({
    key_type        = string
    key_size        = optional(number)
    curve           = optional(string)
    key_opts        = list(string)
    expiration_date = optional(string)
    not_before_date = optional(string)
    tags            = optional(map(string))
  }))
  default = {}
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
