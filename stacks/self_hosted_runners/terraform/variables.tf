//Resource Group and location variables

variable "resource_group_name" {
  description = "The name of the resource group in which to create the storage account."
  type        = string
}

variable "location" {
  description = "The Azure location where the storage account will be created."
  type        = string
}

//Uami 
variable "uami_name" { 
  description = "Name of the User Assigned Managed Identity."
  type        = string
  default = "devops-uami"
}

//Self Hosted Agent Variables
variable "number_of_vms" {
  description = "Number of VMs to create for self hosted agents."
  type        = number
  default     = 1
}
variable "vm_name_prefix" { 
  description = "Prefix for the self hosted agent VM names."
  type        = string
  default     = "gh-selfhosted-linux"
}

variable "admin_username" { 
  description = "Admin username for the self hosted agent VMs."
  type        = string
  default     = "azureuser"
}

variable "admin_password" { 
  description = "Admin password for the self hosted agent VMs."
  type        = string
}

variable "linux_vm_size" {
  description = "The size of the Linux VM for self hosted agents."
  type        = string
  default     = "Standard_D2S_v5"
}





#VM networking variables

variable "vnet_address_space" { 
  description = "The address space for the management VNet."
  type        = list(string)
}

variable "linux_vm_subnet_address_prefix" { 
  description = "Address prefix for the Linux VM subnet."
  type        = list(string)
}

variable "nsg_name" {
  description = "Name of the Network Security Group for the VMs."
  type        = string
  default     = "sh-linux-vm-nsg"
}

variable "vnet_name" { 
  description = "Name of the Virtual Network for the VMs."
  type        = string
  default     = "sh-linux-vnet"
}

variable "subnet_name" { 
  description = "Name of the subnet for the VMs."
  type        = string
  default     = "sh-linux-vm-subnet"
}


#Self Hoster Runner Variables
variable "runner_file" {
  description = "The self hosted runner tar file."
  type        = string
  default     = "actions-runner-linux-x64-2.329.0.tar.gz"
}

variable "organization" { 
  description = "The GitHub organization for the self hosted runner."
  type        = string
}

variable "repository" { 
  description = "The GitHub repository for the self hosted runner."
  type        = string
}

variable "gh_token" { 
  description = "The GitHub token for authenticating gh cli."
  type        = string
  sensitive   = true
}


