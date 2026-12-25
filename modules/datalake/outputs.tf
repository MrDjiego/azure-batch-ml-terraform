output "storage_account_name" {
  value = azurerm_storage_account.adls.name
}

output "dfs_endpoint" {
  value = azurerm_storage_account.adls.primary_dfs_endpoint
}

output "blob_endpoint" {
  value = azurerm_storage_account.adls.primary_blob_endpoint
}
