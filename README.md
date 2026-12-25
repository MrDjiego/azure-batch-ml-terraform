# Serverless Batch ML & Medallion Data Lake on Azure (Modular Terraform)

Production-grade **Terraform (IaC)** blueprint for scheduled batch machine learning workloads (forecasting, anomaly detection, batch scoring) built on **Azure Data Lake Storage Gen2** and **Azure Container Apps Jobs**, structured with reusable modules, multi-environment isolation (`dev` / `prod`), and remote state locking.

## Architecture Highlights
- **Medallion Data Lake (ADLS Gen2):** Hierarchical namespace (`is_hns_enabled = true`) with `bronze`, `silver`, and `gold` containers provisioned via `for_each`.
- **Granular Least-Privilege RBAC:** Zero-secrets authentication using a User-Assigned Managed Identity with `Storage Blob Data Reader` on `bronze`/`silver` and `Storage Blob Data Contributor` exclusively on `gold`, plus `AcrPull` on Azure Container Registry.
- **Serverless Batch Compute (Scale-to-Zero):** Scheduled `azurerm_container_app_job` (cron-triggered) running on a `WorkloadProfiles` Consumption environment provisioned via `Azure/azapi` (`Microsoft.App/managedEnvironments@2026-07-01`) to explicitly bypass Container Apps Express mode limitations.
- **Observability & Alerting:** Centralized Log Analytics Workspace paired with a KQL Scheduled Query Alert (`azurerm_monitor_scheduled_query_rules_alert_v2`) to detect batch job execution failures.
- **Production Terraform Practices:** Reusable modules (`datalake`, `batch_job`, `monitoring`), isolated `dev` and `prod` environments, `azurerm` remote state backend with lease locking, and matrix CI validation in GitHub Actions.

## Repository Structure
```text
.
├── bootstrap/
│   └── setup_backend.sh          # Provisions the remote tfstate Storage Account
├── modules/
│   ├── datalake/                 # ADLS Gen2 + Medallion layers + granular RBAC
│   ├── batch_job/                # ACR + Managed Identity + azapi ACA Env + Cron Job
│   └── monitoring/               # Log Analytics Workspace + KQL failure alert
├── environments/
│   ├── dev/                      # 0.25 CPU / 0.5Gi, every 6h, dev.tfstate
│   └── prod/                     # 1.0 CPU / 2Gi, daily 02:00 UTC, prod.tfstate
└── .github/workflows/
    └── ci.yml                    # Recursive fmt check + matrix validate (dev/prod)
```

## Quick Start

```bash
# 1. Provision remote state backend
./bootstrap/setup_backend.sh

# 2. Deploy dev environment
cd environments/dev
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)

terraform init \
  -backend-config="resource_group_name=rg-tfstate-batchml" \
  -backend-config="storage_account_name=<YOUR_SA_NAME>" \
  -backend-config="container_name=tfstate"

terraform plan
terraform apply
```

### Tear Down ($0 Cost)
```bash
terraform destroy
az group delete --name rg-tfstate-batchml --yes --no-wait
```
