variable "name" {
  description = "Name of the virtual machine"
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

variable "subnet_id" {
  description = "ID of an existing subnet for the NIC"
  type        = string
}

variable "size" {
  description = "Size of the virtual machine"
  type        = string
  default     = "Standard_D2s_v6"
}

variable "admin_username" {
  description = "Administrator username for the VM"
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for the admin user. Preferred over password auth"
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Administrator password. Used only when admin_ssh_public_key is null"
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.admin_password != null || var.admin_ssh_public_key != null
    error_message = "Provide admin_ssh_public_key or admin_password."
  }
}

variable "image" {
  description = "Source image reference"
  type = object({
    publisher = optional(string, "Canonical")
    offer     = optional(string, "0001-com-ubuntu-server-jammy")
    sku       = optional(string, "22_04-lts-gen2")
    version   = optional(string, "latest")
  })
  default = {}
}

variable "os_disk_type" {
  description = "Storage account type for the OS disk"
  type        = string
  default     = "StandardSSD_LRS"
}

variable "public_ip_id" {
  description = "ID of an existing public IP for the NIC. Null keeps the VM private"
  type        = string
  default     = null
}

variable "nsg_id" {
  description = "ID of an existing network security group to associate with the NIC"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
