variable "name" {
  description = "Name of the Static Web App"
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

variable "sku_tier" {
  description = "SKU tier: Free or Standard"
  type        = string
  default     = "Free"

  validation {
    condition     = contains(["Free", "Standard"], var.sku_tier)
    error_message = "sku_tier must be 'Free' or 'Standard'."
  }
}

variable "sku_size" {
  description = "SKU size"
  type        = string
  default     = "Free"
}

variable "app_settings" {
  description = "Application settings for the Static Web App"
  type        = map(string)
  default     = {}
}

variable "custom_domain" {
  description = "Custom domain name. Null skips domain setup"
  type        = string
  default     = null
}

variable "validation_type" {
  description = "Domain validation type: cname-delegation or dns-txt-token"
  type        = string
  default     = "cname-delegation"

  validation {
    condition     = contains(["cname-delegation", "dns-txt-token"], var.validation_type)
    error_message = "validation_type must be 'cname-delegation' or 'dns-txt-token'."
  }
}

variable "identity_type" {
  description = "Managed identity type (Standard SKU only). Null omits identity"
  type        = string
  default     = null
}

variable "identity_ids" {
  description = "User-assigned identity IDs (when identity_type includes UserAssigned)"
  type        = list(string)
  default     = null
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
