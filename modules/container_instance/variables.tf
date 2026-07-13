variable "name" {
  description = "Name of the container group"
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

variable "container_name" {
  description = "Name of the container inside the group"
  type        = string
}

variable "image" {
  description = "Container image, including tag"
  type        = string
}

variable "cpu" {
  description = "CPU cores for the container"
  type        = number
  default     = 1
}

variable "memory_gb" {
  description = "Memory in GB for the container"
  type        = number
  default     = 1.5
}

variable "port" {
  description = "Port the container exposes"
  type        = number
  default     = 80
}

variable "protocol" {
  description = "Protocol for the exposed port"
  type        = string
  default     = "TCP"
}

variable "environment_variables" {
  description = "Environment variables for the container"
  type        = map(string)
  default     = {}
}

variable "os_type" {
  description = "OS type: Linux or Windows"
  type        = string
  default     = "Linux"
}

variable "restart_policy" {
  description = "Restart policy: Always, OnFailure or Never"
  type        = string
  default     = "Always"
}

variable "ip_address_type" {
  description = "IP address type: Private or Public"
  type        = string
  default     = "Private"

  validation {
    condition     = var.ip_address_type != "Private" || var.subnet_id != null
    error_message = "Private ip_address_type requires subnet_id."
  }
}

variable "subnet_id" {
  description = "ID of an existing subnet delegated to Microsoft.ContainerInstance/containerGroups. Required when private"
  type        = string
  default     = null
}

variable "dns_name_label" {
  description = "DNS name label for a public IP. Ignored when private"
  type        = string
  default     = null
}

variable "registry_server" {
  description = "Private registry server for image pulls. Null for public images"
  type        = string
  default     = null

  validation {
    condition     = var.registry_server == null || var.identity_ids != null
    error_message = "registry_server requires identity_ids for authenticated pulls."
  }
}

variable "identity_ids" {
  description = "User-assigned identity IDs. First ID is used for registry pulls"
  type        = list(string)
  default     = null
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
