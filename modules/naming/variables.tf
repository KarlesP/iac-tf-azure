variable "workload" {
  description = "Workload or application name, lowercase alphanumeric"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,11}$", var.workload))
    error_message = "Workload must be 2-11 lowercase alphanumeric characters (11 keeps storage account names within 24)."
  }
}

variable "environment" {
  description = "Environment: dev, test, stage or prod"
  type        = string

  validation {
    condition     = contains(["dev", "test", "stage", "prod"], var.environment)
    error_message = "Environment must be dev, test, stage or prod."
  }
}

variable "location" {
  description = "Azure region (full name, e.g. westeurope); shortened per the built-in map"
  type        = string
}

variable "instance" {
  description = "Instance number"
  type        = string
  default     = "001"

  validation {
    condition     = can(regex("^[0-9]{2,3}$", var.instance))
    error_message = "Instance must be 2-3 digits."
  }
}
