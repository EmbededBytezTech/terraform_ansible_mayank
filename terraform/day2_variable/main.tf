# 1. Terraform Settings & Providers
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# 2. Configure Provider
provider "azurerm" {
  features {}
  resource_provider_registrations = "none" 
}

######### Variable Definitions #########

variable "resource_group_name" {
  description = "The name of the existing resource group"
  type        = string
  default     = "rg-my-terraform-demo"
}

variable "environment" {
  description = "The environment tag (e.g., dev, staging, prod)"
  type        = string
  default     = "staging"
}

variable "storage_account_tier" {
  description = "Defines the Tier to use for this storage account"
  type        = string
  default     = "Standard"
}


########### Data Sources & Resources ###########

# 3. Reference Existing RG using the variable
data "azurerm_resource_group" "existing" {
  name = var.resource_group_name
}

# 4. Generate random string
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# 5. Create Storage Account using variables
resource "azurerm_storage_account" "example" {
  name                     = "stdemoterra${random_string.suffix.result}"
  resource_group_name      = data.azurerm_resource_group.existing.name
  location                 = data.azurerm_resource_group.existing.location
  
  account_tier             = var.storage_account_tier
  account_replication_type = "LRS"

  tags = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

############### Outputs ###############

# 6. Output
output "storage_account_name" {
  value = azurerm_storage_account.example.name
}