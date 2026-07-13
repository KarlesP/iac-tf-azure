variable "name" {
  description = "Key Vault name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Resource group to create for this deployment"
  type        = string
}

variable "sku_name" {
  description = "Key Vault SKU"
  type        = string
  default     = "standard"
}

variable "purge_protection_enabled" {
  description = "Purge protection. Keep true in prod; false lets dev/e2e destroys purge cleanly"
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Whether the vault is publicly reachable"
  type        = bool
  default     = false
}

variable "network_acls" {
  description = "Network ACLs passed through to the module"
  type = object({
    default_action             = optional(string, "Deny")
    bypass                     = optional(string, "AzureServices")
    ip_rules                   = optional(list(string), [])
    virtual_network_subnet_ids = optional(list(string), [])
  })
  default = {}
}

variable "tags" {
  description = "Tags for all resources"
  type        = map(string)
}
