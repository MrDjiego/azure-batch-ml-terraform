resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

locals {
  env           = "dev"
  project       = "batchml"
  prefix        = "${local.project}-${local.env}"
  datalake_name = "dl${local.project}${local.env}${random_string.suffix.result}"
  acr_name      = "acr${local.project}${local.env}${random_string.suffix.result}"
  tags = {
    project     = local.project
    environment = local.env
    managed_by  = "terraform"
  }
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-${local.prefix}"
  location = "canadacentral"
  tags     = local.tags
}

module "monitoring" {
  source              = "../../modules/monitoring"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  workspace_name      = "law-${local.prefix}-${random_string.suffix.result}"
  alert_name          = "alert-${local.prefix}-job-fail"
  tags                = local.tags
}

module "batch_job" {
  source                    = "../../modules/batch_job"
  resource_group_id         = azurerm_resource_group.rg.id
  resource_group_name       = azurerm_resource_group.rg.name
  location                  = azurerm_resource_group.rg.location
  project_prefix            = local.prefix
  acr_name                  = local.acr_name
  log_analytics_customer_id = module.monitoring.workspace_customer_id
  log_analytics_shared_key  = module.monitoring.workspace_shared_key
  datalake_dfs_endpoint     = "https://${local.datalake_name}.dfs.core.windows.net/"
  cron_expression           = "0 */6 * * *"
  cpu                       = 0.25
  memory                    = "0.5Gi"
  tags                      = local.tags
}

module "datalake" {
  source               = "../../modules/datalake"
  resource_group_name  = azurerm_resource_group.rg.name
  location             = azurerm_resource_group.rg.location
  storage_account_name = local.datalake_name
  job_principal_id     = module.batch_job.job_principal_id
  tags                 = local.tags
}
