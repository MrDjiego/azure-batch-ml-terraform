variable "resource_group_id" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "project_prefix" {
  type = string
}

variable "acr_name" {
  type = string
}

variable "log_analytics_customer_id" {
  type = string
}

variable "log_analytics_shared_key" {
  type      = string
  sensitive = true
}

variable "datalake_dfs_endpoint" {
  type = string
}

variable "cron_expression" {
  type = string
}

variable "cpu" {
  type = number
}

variable "memory" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
