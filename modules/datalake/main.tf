locals {
  medallion_layers = toset(["bronze", "silver", "gold"])
  read_only_layers = toset(["bronze", "silver"])
}

resource "azurerm_storage_account" "adls" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  is_hns_enabled           = true
  tags                     = var.tags
}

resource "azurerm_storage_container" "layers" {
  for_each              = local.medallion_layers
  name                  = each.value
  storage_account_id    = azurerm_storage_account.adls.id
  container_access_type = "private"
}

# Least-Privilege RBAC: Read-Only on bronze & silver
resource "azurerm_role_assignment" "read_layers" {
  for_each             = local.read_only_layers
  scope                = azurerm_storage_container.layers[each.value].id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = var.job_principal_id
}

# Least-Privilege RBAC: Read/Write on gold (predictions & outputs)
resource "azurerm_role_assignment" "write_gold" {
  scope                = azurerm_storage_container.layers["gold"].id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.job_principal_id
}
