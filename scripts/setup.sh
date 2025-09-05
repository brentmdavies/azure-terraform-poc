#!/bin/bash

set -euo pipefail

REQUIRED_CMDS=(az)

for cmd in "${REQUIRED_CMDS[@]}"; do
	if ! command -v "$cmd" >/dev/null 2>&1; then
		echo "Error: required command '$cmd' is not installed or not in PATH. Please install it and try again." >&2
		exit 1
	fi
done

echo "Checking required environment variables..."
REQUIRED_VARS=(AZURE_CLIENT_ID AZURE_CLIENT_SECRET AZURE_TENANT_ID AZURE_SUBSCRIPTION_ID STORAGE_ACCOUNT_NAME CONTAINER_NAME RESOURCE_GROUP_NAME LOCATION)
missing=()
for v in "${REQUIRED_VARS[@]}"; do
	if [ -z "${!v:-}" ]; then
		missing+=("$v")
	fi
done

if [ ${#missing[@]} -ne 0 ]; then
	echo "The following required environment variables are not set: ${missing[*]}" >&2
	echo "Please export them before running this script. Example: export AZURE_CLIENT_ID=xxxxx" >&2
	exit 2
fi

echo "Logging into Azure CLI using service principal..."
az login --service-principal -u "$AZURE_CLIENT_ID" -p "$AZURE_CLIENT_SECRET" --tenant "$AZURE_TENANT_ID"

echo "Setting the Azure subscription..."
az account set --subscription "$AZURE_SUBSCRIPTION_ID"

echo "Preparing the backend storage (storage account and container)..."
az group create --name "$RESOURCE_GROUP_NAME" --location "$LOCATION"
az storage account create --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP_NAME" --location "$LOCATION" --sku Standard_LRS --kind StorageV2
az storage container create --name "$CONTAINER_NAME" --account-name "$STORAGE_ACCOUNT_NAME"

echo "Setup completed successfully."
