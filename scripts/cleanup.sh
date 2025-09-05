#!/bin/bash

set -e

RESOURCE_GROUP_NAME="your-resource-group-name"
LOCATION="your-location"

echo "Deleting resource group: $RESOURCE_GROUP_NAME in location: $LOCATION"
az group delete --name $RESOURCE_GROUP_NAME --yes --no-wait

echo "Cleanup completed."
