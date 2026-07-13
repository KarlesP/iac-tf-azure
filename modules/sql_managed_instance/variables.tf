variable "name" {
  description = "Name of the SQL Managed Instance"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "subnet_id" {
  description = "ID of an existing subnet delegated to Microsoft.Sql/managedInstances, with the required NSG and route table associated"
  type        = string
}

variable "administrator_login" {
  description = "Administrator login for the managed instance"
  type        = string
}

variable "administrator_login_password" {
  description = "Administrator password for the managed instance"
  type        = string
  sensitive   = true
}

variable "license_type" {
  description = "License type: 'BasePrice' or 'LicenseIncluded'"
  type        = string
  default     = "BasePrice"
}

variable "sku_name" {
  description = "SKU of the managed instance"
  type        = string
  default     = "GP_Gen5"
}

variable "vcores" {
  description = "Number of vCores"
  type        = number
  default     = 4
}

variable "storage_size_in_gb" {
  description = "Storage size in GB"
  type        = number
  default     = 32
}

variable "public_data_endpoint_enabled" {
  description = "Whether the public data endpoint is enabled"
  type        = bool
  default     = false
}

variable "identity_ids" {
  description = "User-assigned identity IDs. Null uses a system-assigned identity"
  type        = list(string)
  default     = null
}

variable "database_names" {
  description = "Names of managed databases to create"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
