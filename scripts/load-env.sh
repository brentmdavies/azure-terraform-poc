#!/bin/bash


if [ -f ".env" ]; then
    echo "Loading environment variables from .env..."
    export $(cat .env | grep -v '^#' | xargs)
    echo "Environment variables loaded successfully."
    echo "Storage account: $STORAGE_ACCOUNT_NAME"
    echo "Resource group: $RESOURCE_GROUP_NAME"
else
    echo "Error: .env file not found. Please run setup.sh first."
    exit 1
fi
