#!/bin/bash

set -e

echo "=== Azure Terraform PoC Setup Verification ==="
echo

if [ ! -f ".env" ]; then
    echo "ERROR: .env file not found"
    exit 1
else
    echo "OK: .env file exists"
fi

source .env

echo "Checking required tools..."
terraform version > /dev/null 2>&1 && echo "OK: Terraform installed" || echo "ERROR: Terraform not found"
az version > /dev/null 2>&1 && echo "OK: Azure CLI installed" || echo "ERROR: Azure CLI not found"

echo "Checking Azure authentication..."
az account show > /dev/null 2>&1 && echo "OK: Azure CLI logged in" || echo "ERROR: Not logged into Azure CLI"

echo "Checking Azure resources..."
az group show --name "$RESOURCE_GROUP_NAME" > /dev/null 2>&1 && echo "OK: Resource group exists" || echo "ERROR: Resource group not found"

az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP_NAME" > /dev/null 2>&1 && echo "OK: Storage account exists" || echo "ERROR: Storage account not found"

az storage container show --name "$CONTAINER_NAME" --account-name "$STORAGE_ACCOUNT_NAME" > /dev/null 2>&1 && echo "OK: Storage container exists" || echo "ERROR: Storage container not found"

echo "Testing Terraform configuration..."
terraform init > /dev/null 2>&1 && echo "OK: Terraform init successful" || echo "ERROR: Terraform init failed"
terraform validate > /dev/null 2>&1 && echo "OK: Terraform configuration valid" || echo "ERROR: Terraform configuration invalid"

echo
echo "=== Setup Summary ==="
echo "Resource Group: $RESOURCE_GROUP_NAME"
echo "Storage Account: $STORAGE_ACCOUNT_NAME"
echo "Service Principal ID: $AZURE_CLIENT_ID"
echo "Subscription: $AZURE_SUBSCRIPTION_ID"
echo
echo "Next steps:"
echo "1. Run 'terraform plan' to see what will be created"
echo "2. Run 'terraform apply' to create the infrastructure"
echo "3. Configure GitHub secrets for CI/CD (see README.md)"
echo