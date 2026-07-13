variable "name" {
  description = "Name of the Container Registry. Alphanumeric, globally unique"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.name))
    error_message = "ACR name must be 5-50 alphanumeric characters."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "sku" {
  description = "The ACR SKU: Basic, Standard or Premium"
  type        = string
  default     = "Premium"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "SKU must be Basic, Standard or Premium."
  }
}

variable "admin_enabled" {
  description = "Whether the admin user is enabled"
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Whether the registry is accessible from public networks"
  type        = bool
  default     = false
}

variable "allowed_ip_ranges" {
  description = "IP ranges allowed through the registry firewall (Premium SKU only). Empty omits the network rule set"
  type        = list(string)
  default     = []
}

variable "identity_ids" {
  description = "User-assigned identity IDs. Null uses a system-assigned identity"
  type        = list(string)
  default     = null
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
