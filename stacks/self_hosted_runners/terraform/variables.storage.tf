//Storage Account and Blob Container Variables
variable "storage_account_name" {
  description = "The name of the storage account. Must be globally unique."
  type        = string
}

variable "account_tier" {
  description = "The tier of the storage account."
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "The replication type of the storage account."
  type        = string
  default     = "LRS"
}

variable "min_tls_version" {
  description = "The minimum TLS version to be permitted on requests to storage."
  type        = string
  default     = "TLS1_2"
}

variable "allow_blob_public_access" {
  description = "Allow or disallow public access to all blobs or containers in the storage account."
  type        = bool
  default     = true
}

variable "tags" {
  description = "A mapping of tags to assign to the resource."
  type        = map(string)
  default     = {}
}

variable "blob_container_name" {
  description = "The name of the blob container."
  type        = string
}

variable "container_access_type" {
  description = "The access level for the container."
  type        = string
  default     = "private"
}

variable "container_app_subnet_name" {
  description = "Name of the subnet for Container App."
  type        = string
  default     = "containerapp-subnet"
  
}

variable "zip_path" {
  description = "Path to the zip file containing the application code."
  type        = string
  default = "./backup.bak"
  
}