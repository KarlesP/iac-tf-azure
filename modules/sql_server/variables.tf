variable "name" {
  description = "Name of the SQL Server"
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

variable "administrator_login" {
  description = "Administrator login for the SQL Server"
  type        = string
}

variable "administrator_login_password" {
  description = "Administrator password for the SQL Server"
  type        = string
  sensitive   = true
}

variable "sql_version" {
  description = "Version of the SQL Server"
  type        = string
  default     = "12.0"
}

variable "public_network_access_enabled" {
  description = "Whether the SQL Server is accessible from public networks"
  type        = bool
  default     = false
}

variable "azuread_administrator" {
  description = "Optional Azure AD administrator for the SQL Server"
  type = object({
    login_username = string
    object_id      = string
  })
  default = null
}

variable "database_name" {
  description = "Name of the database to create"
  type        = string
}

variable "collation" {
  description = "Collation of the database"
  type        = string
  default     = "SQL_Latin1_General_CP1_CI_AS"
}

variable "license_type" {
  description = "License type for the database. Ignored for serverless SKUs"
  type        = string
  default     = "LicenseIncluded"
}

variable "max_size_gb" {
  description = "Maximum size of the database in GB"
  type        = number
  default     = 2
}

variable "read_scale" {
  description = "Whether read scale-out is enabled"
  type        = bool
  default     = false
}

variable "sku_name" {
  description = "SKU of the database (e.g. S0, GP_S_Gen5_1)"
  type        = string
  default     = "S0"
}

variable "zone_redundant" {
  description = "Whether the database is zone redundant"
  type        = bool
  default     = false
}

variable "enclave_type" {
  description = "Enclave type for the database"
  type        = string
  default     = "VBS"
}

variable "long_term_retention" {
  description = "Long-term backup retention (ISO 8601 durations; PT0S disables)"
  type = object({
    weekly  = optional(string, "PT0S")
    monthly = optional(string, "PT0S")
    yearly  = optional(string, "PT0S")
  })
  default = {}
}

variable "identity_ids" {
  description = "User-assigned identity IDs for the database. Null omits identity"
  type        = list(string)
  default     = null
}

variable "firewall_rules" {
  description = "Firewall rules keyed by rule name"
  type = map(object({
    start_ip_address = string
    end_ip_address   = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
