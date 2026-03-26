# 1. Terraform Settings & Providers
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0" # Using the latest major version for 2026
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# 2. Configure the Azure Provider
provider "azurerm" {
  features {}

  # Add this line to skip the automatic registration check
  resource_provider_registrations = "none"
}


# 3. Create a Resource Group
resource "azurerm_resource_group" "example" {
  name     = "rg-my-terraform-demo"
  location = "East US"
}