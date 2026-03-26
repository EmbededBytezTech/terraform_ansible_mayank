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
  # --- NEW BACKEND SECTION ---
  backend "azurerm" {
    resource_group_name  = "rg-my-terraform-demo"
    storage_account_name = "statefilestoredemo"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
    #use_azuread_auth     = true  
  }
}

# 2. Configure the Azure Provider
provider "azurerm" {
  features {}
  # Adding this as a safeguard based on your previous error
  resource_provider_registrations = "none" 
}

# 3. Reference the EXISTING Resource Group
# We use 'data' instead of 'resource'
data "azurerm_resource_group" "existing" {
  name = "rg-my-terraform-demo"
}

# 4. Generate a random string
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# 5. Create a Storage Account inside the existing RG
resource "azurerm_storage_account" "example" {
  name                     = "stdemoterra${random_string.suffix.result}"
  
  # Reference the data source properties here
  resource_group_name      = data.azurerm_resource_group.existing.name
  location                 = data.azurerm_resource_group.existing.location
  
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    environment = "staging"
    managed_by  = "terraform"
  }
}

# 6. Output
output "storage_account_name" {
  value = azurerm_storage_account.example.name
}