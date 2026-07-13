variable "name" {
  description = "Cosmos DB account name. Must be globally unique"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Primary location for the Cosmos DB account"
  type        = string
}

variable "database_name" {
  description = "Cosmos DB SQL database name"
  type        = string
  default     = "appdb"
}

variable "offer_type" {
  description = "The offer type of the Cosmos DB account"
  type        = string
  default     = "Standard"
}

variable "kind" {
  description = "Kind of Cosmos DB account: GlobalDocumentDB, MongoDB or Parse"
  type        = string
  default     = "GlobalDocumentDB"
}

variable "consistency_level" {
  description = "Cosmos DB consistency level"
  type        = string
  default     = "Session"
}

variable "capabilities" {
  description = "Capabilities to enable on the account"
  type        = list(string)
  default     = ["EnableServerless"]
}

variable "automatic_failover_enabled" {
  description = "Whether automatic failover is enabled"
  type        = bool
  default     = true
}

variable "multiple_write_locations_enabled" {
  description = "Whether multiple write locations are enabled"
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Whether the account is accessible from public networks"
  type        = bool
  default     = false
}

variable "ip_ranges" {
  description = "IP ranges (CIDR) allowed through the Cosmos DB firewall"
  type        = list(string)
  default     = []
}

variable "private_endpoint_subnet_id" {
  description = "ID of an existing subnet for a private endpoint. Null disables the private endpoint"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
