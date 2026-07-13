variable "storage_account_name" {
  description = "The name of the existing storage account in which to create the tables"
  type        = string
}

variable "table_names" {
  description = "Names of the tables to create"
  type        = list(string)

  validation {
    condition     = length(var.table_names) > 0
    error_message = "Provide at least one table name."
  }
}
