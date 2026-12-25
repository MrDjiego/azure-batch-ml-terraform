output "job_principal_id" {
  value = azurerm_user_assigned_identity.job.principal_id
}

output "job_name" {
  value = azurerm_container_app_job.ml_batch.name
}

output "acr_login_server" {
  value = azurerm_container_registry.acr.login_server
}
