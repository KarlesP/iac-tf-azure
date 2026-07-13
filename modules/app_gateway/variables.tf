variable "name" {
  description = "Name of the Application Gateway"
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

variable "subnet_id" {
  description = "ID of the dedicated Application Gateway subnet"
  type        = string
}

variable "sku_name" {
  description = "SKU name for the Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "sku_tier" {
  description = "SKU tier for the Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "sku_capacity" {
  description = "Instance count for the Application Gateway"
  type        = number
  default     = 2
}

variable "public_ip_id" {
  description = "ID of a public IP for the public frontend. Null means no public frontend"
  type        = string
  default     = null

  validation {
    condition     = var.public_ip_id != null || var.private_ip_address != null
    error_message = "Configure at least one frontend: public_ip_id and/or private_ip_address."
  }
}

variable "private_ip_address" {
  description = "Static private IP for the private frontend. Null means no private frontend"
  type        = string
  default     = null
}

variable "frontend_ports" {
  description = "Frontend ports, keyed by port name"
  type        = map(number)
  default     = { http = 80 }
}

variable "backend_address_pools" {
  description = "Backend address pools"
  type = list(object({
    name         = string
    fqdns        = optional(list(string))
    ip_addresses = optional(list(string))
  }))
  default = [{ name = "backend-pool" }]
}

variable "backend_http_settings" {
  description = "Backend HTTP settings collections"
  type = list(object({
    name                  = string
    port                  = optional(number, 80)
    protocol              = optional(string, "Http")
    cookie_based_affinity = optional(string, "Disabled")
    request_timeout       = optional(number, 60)
    probe_name            = optional(string)
  }))
  default = [{ name = "http-settings" }]
}

variable "http_listeners" {
  description = "HTTP listeners. 'frontend' selects the frontend IP configuration: 'public' or 'private'"
  type = list(object({
    name               = string
    frontend           = optional(string, "private")
    frontend_port_name = optional(string, "http")
    protocol           = optional(string, "Http")
    host_name          = optional(string)
  }))
  default = [{ name = "http-listener" }]

  validation {
    condition     = alltrue([for l in var.http_listeners : contains(["public", "private"], l.frontend)])
    error_message = "Listener 'frontend' must be 'public' or 'private'."
  }
}

variable "request_routing_rules" {
  description = "Request routing rules"
  type = list(object({
    name                       = string
    rule_type                  = optional(string, "Basic")
    http_listener_name         = string
    backend_address_pool_name  = string
    backend_http_settings_name = string
    priority                   = number
  }))
  default = [{
    name                       = "routing-rule"
    http_listener_name         = "http-listener"
    backend_address_pool_name  = "backend-pool"
    backend_http_settings_name = "http-settings"
    priority                   = 100
  }]
}

variable "tags" {
  description = "Tags to assign to all resources"
  type        = map(string)
}
