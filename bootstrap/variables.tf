variable "github_repository" {
  description = "Your fork/clone in owner/name form, e.g. contoso/iac-tf-azure"
  type        = string

  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "Use owner/name form, e.g. contoso/iac-tf-azure."
  }
}

variable "environments" {
  description = "GitHub environments to trust (one federated credential each)"
  type        = list(string)
  default     = ["dev", "prod"]
}

variable "location" {
  description = "Azure region for the state resources"
  type        = string
  default     = "westeurope"
}

variable "state_resource_group_name" {
  description = "Resource group for terraform state"
  type        = string
  default     = "rg-tfstate"
}

variable "state_storage_account_name" {
  description = "Globally unique storage account name for terraform state"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.state_storage_account_name))
    error_message = "3-24 lowercase letters and numbers."
  }
}

variable "state_container_name" {
  description = "Blob container for terraform state"
  type        = string
  default     = "tfstate"
}
