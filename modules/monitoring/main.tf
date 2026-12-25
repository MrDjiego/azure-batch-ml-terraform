resource "azurerm_log_analytics_workspace" "law" {
  name                = var.workspace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "job_failure" {
  name                  = var.alert_name
  resource_group_name   = var.resource_group_name
  location              = var.location
  evaluation_frequency  = "PT15M"
  window_duration       = "PT15M"
  scopes                = [azurerm_log_analytics_workspace.law.id]
  severity              = 2
  display_name          = "Batch ML Job Execution Failure"
  description           = "Triggers when a scheduled Batch ML Container App Job reports a failure."
  enabled               = true
  skip_query_validation = true
  tags                  = var.tags

  criteria {
    query                   = <<-QUERY
      ContainerAppSystemLogs_CL
      | where Log_s contains "Failed" or Reason_s == "Failed"
    QUERY
    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0
  }
}
