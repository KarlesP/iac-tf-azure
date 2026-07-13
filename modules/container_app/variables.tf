variable "name" {
  description = "Name of the Container App"
  type        = string
}

variable "environment_name" {
  description = "Name of the Container App Environment"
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

variable "infrastructure_subnet_id" {
  description = "ID of an existing subnet for the environment infrastructure. Null uses a managed network"
  type        = string
  default     = null
}

variable "log_analytics_workspace_id" {
  description = "ID of an existing Log Analytics workspace for environment logs. Null disables"
  type        = string
  default     = null
}

variable "container_name" {
  description = "Name of the container"
  type        = string
}

variable "image" {
  description = "Container image to deploy, including tag"
  type        = string
}

variable "cpu" {
  description = "CPU cores for the container"
  type        = number
  default     = 0.5
}

variable "memory" {
  description = "Memory for the container (e.g. '2.0Gi')"
  type        = string
  default     = "1.0Gi"
}

variable "revision_mode" {
  description = "Revision mode: Single or Multiple"
  type        = string
  default     = "Single"
}

variable "min_replicas" {
  description = "Minimum number of replicas"
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Maximum number of replicas"
  type        = number
  default     = 2
}

variable "cpu_scale_utilization" {
  description = "CPU utilization percentage that triggers scale-out"
  type        = string
  default     = "80"
}

variable "identity_ids" {
  description = "User-assigned identity IDs. Required when registry_server is set (first ID is used for registry pulls)"
  type        = list(string)
  default     = null
}

variable "registry_server" {
  description = "Container registry login server for private image pulls. Null for public images"
  type        = string
  default     = null

  validation {
    condition     = var.registry_server == null || var.identity_ids != null
    error_message = "registry_server requires identity_ids for authenticated pulls."
  }
}

variable "external_ingress_enabled" {
  description = "Whether ingress is reachable from outside the environment"
  type        = bool
  default     = false
}

variable "target_port" {
  description = "Target port for ingress"
  type        = number
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
