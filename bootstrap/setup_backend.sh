#!/usr/bin/env bash
set -euo pipefail

RG_NAME="rg-tfstate-batchml"
LOCATION="southcentralus"
SA_NAME="sttfstatebatchml$RANDOM"
CONTAINER_NAME="tfstate"

echo "Creating Remote State Storage Account: $SA_NAME in $RG_NAME..."
az group create --name "$RG_NAME" --location "$LOCATION" -o none
az storage account create \
  --resource-group "$RG_NAME" \
  --name "$SA_NAME" \
  --sku Standard_LRS \
  --encryption-services blob \
  -o none

az storage container create \
  --name "$CONTAINER_NAME" \
  --account-name "$SA_NAME" \
  --auth-mode login \
  -o none

echo ""
echo "Remote state backend ready. Export these values or pass them to terraform init:"
echo "  resource_group_name  = \"$RG_NAME\""
echo "  storage_account_name = \"$SA_NAME\""
echo "  container_name       = \"$CONTAINER_NAME\""
