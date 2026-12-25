output "workspace_id" {
  value = azurerm_log_analytics_workspace.law.id
}

output "workspace_customer_id" {
  value = azurerm_log_analytics_workspace.law.workspace_id
}

output "workspace_shared_key" {
  value     = azurerm_log_analytics_workspace.law.primary_shared_key
  sensitive = true
}
