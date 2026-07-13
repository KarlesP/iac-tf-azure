variable "resource_group_name" {
  description = "Existing resource group for all AVD resources"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "host_pool_name" {
  description = "Name of the AVD host pool"
  type        = string
}

variable "host_pool_type" {
  description = "Host pool type: 'Pooled' or 'Personal'"
  type        = string
  default     = "Pooled"
}

variable "load_balancer_type" {
  description = "Load balancing type: 'DepthFirst' or 'BreadthFirst'"
  type        = string
  default     = "DepthFirst"
}

variable "validate_environment" {
  description = "Enable environment validation for the host pool"
  type        = bool
  default     = true
}

variable "maximum_sessions" {
  description = "Maximum sessions per host (Pooled host pools only)"
  type        = number
  default     = 16
}

variable "custom_rdp_properties" {
  description = "Custom RDP properties"
  type        = string
  default     = null
}

variable "application_group_name" {
  description = "Name of the AVD application group"
  type        = string
  default     = "desktop-ag"
}

variable "application_group_type" {
  description = "Application group type: 'Desktop' or 'RemoteApp'"
  type        = string
  default     = "Desktop"
}

variable "registration_expiration_date" {
  description = "RFC3339 expiration for the host pool registration token. Null defaults to 48h from plan time"
  type        = string
  default     = null
}

variable "vmss_name" {
  description = "Name of the session host VM Scale Set"
  type        = string
}

variable "vm_size" {
  description = "VM size for session hosts"
  type        = string
  default     = "Standard_D4s_v3"
}

variable "instance_count" {
  description = "Number of session host instances"
  type        = number
  default     = 2
}

variable "admin_username" {
  description = "Local administrator username for session hosts"
  type        = string
}

variable "admin_password" {
  description = "Local administrator password for session hosts"
  type        = string
  sensitive   = true
}

variable "subnet_id" {
  description = "ID of an existing subnet for the session hosts"
  type        = string
}

variable "upgrade_mode" {
  description = "VMSS upgrade mode: Manual, Automatic or Rolling"
  type        = string
  default     = "Manual"
}

variable "image" {
  description = "Source image reference for session hosts"
  type = object({
    publisher = optional(string, "MicrosoftWindowsDesktop")
    offer     = optional(string, "windows-11")
    sku       = optional(string, "win11-22h2-pro-multisession")
    version   = optional(string, "latest")
  })
  default = {}
}

variable "os_disk_type" {
  description = "Storage account type for OS disks"
  type        = string
  default     = "Premium_LRS"
}

variable "os_disk_caching" {
  description = "OS disk caching"
  type        = string
  default     = "ReadWrite"
}

variable "domain_join" {
  description = "Registration + domain-join configuration. Null skips the extension"
  type = object({
    script_file_uris = list(string)
    domain_name      = string
    username         = string
    password         = string
  })
  default   = null
  sensitive = true
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
