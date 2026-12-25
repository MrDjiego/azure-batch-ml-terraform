output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "datalake_name" {
  value = module.datalake.storage_account_name
}

output "datalake_dfs_endpoint" {
  value = module.datalake.dfs_endpoint
}

output "batch_job_name" {
  value = module.batch_job.job_name
}

output "acr_login_server" {
  value = module.batch_job.acr_login_server
}
