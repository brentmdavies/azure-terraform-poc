terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # Remote backend: Azure Blob Storage
  # Storage account and container configured automatically
  backend "azurerm" {
    resource_group_name  = "rg-terraform-poc"
    storage_account_name = "tfstatepoc7b19327e"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}

module "networking" {
  source = "./modules/networking"

  resource_group_name = var.resource_group_name
  location            = var.location
}

module "aks" {
  source = "./modules/aks"

  resource_group_name = module.networking.resource_group_name
  vnet_name           = module.networking.vnet_name
  aks_subnet_id       = module.networking.aks_subnet_id
  location            = var.location
}
