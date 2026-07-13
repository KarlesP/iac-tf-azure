variable "virtual_machine_id" {
  description = "ID of the existing VM to apply extensions to"
  type        = string
}

variable "scripts" {
  description = "PowerShell script content keyed by extension name. Pass file(\"...\") from the caller"
  type        = map(string)
}

variable "publisher" {
  description = "Publisher of the VM extension"
  type        = string
  default     = "Microsoft.Compute"
}

variable "type" {
  description = "Type of the VM extension"
  type        = string
  default     = "CustomScriptExtension"
}

variable "type_handler_version" {
  description = "Version of the extension handler"
  type        = string
  default     = "1.10"
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
