variable "resource_group_name" {
  type        = string
  description = "Name of the resource group to create/use"
  default     = "rg-terraform-poc"
}

variable "location" {
  type        = string
  description = "Azure region to deploy into"
  default     = "eastus"
}
