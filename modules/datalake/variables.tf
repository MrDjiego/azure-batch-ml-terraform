variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "storage_account_name" {
  type = string
}

variable "job_principal_id" {
  description = "Principal ID of the Batch ML Job Managed Identity"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
