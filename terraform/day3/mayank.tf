variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-storage-demo_1"
}

variable "location" {
  description = "Azure region to deploy resources"
  type        = string
  default     = "East US"
}

variable "storage_account_name" {
  description = "The name of the storage account (must be globally unique and lowercase)"
  type        = string
  default     = "demostoragemayank"
}

variable "tier" {
  description = "Storage Tier (Standard or Premium)"
  type        = string
  default     = "Standard"
}

variable "replication" {
  description = "Replication type (LRS, GRS, RAGRS, etc.)"
  type        = string
  default     = "LRS"
}

#########################################

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # Remote Backend Configuration
  backend "azurerm" {
    resource_group_name  = "rg-my-terraform-demo"
    storage_account_name = "statefilestoredemo"
    container_name       = "tfstate"
    key                  = "demo.tfstate"
  }
}

provider "azurerm" {
  features {}
}

# Create a Resource Group
resource "azurerm_resource_group" "example" {
  name     = var.resource_group_name
  location = var.location
}

# Create the Storage Account
resource "azurerm_storage_account" "example" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.example.name
  location                 = azurerm_resource_group.example.location
  account_tier             = var.tier
  account_replication_type = var.replication

  tags = {
    environment = "staging"
  }
}

#########################################
# OUTPUTS
#########################################

output "storage_account_id" {
  value       = azurerm_storage_account.example.id
  description = "The ID of the storage account created."
}

output "primary_access_key" {
  value       = azurerm_storage_account.example.primary_access_key
  description = "The primary access key for the storage account."
  sensitive   = true
}