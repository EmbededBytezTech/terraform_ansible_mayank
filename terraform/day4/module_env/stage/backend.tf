terraform {
  backend "azurerm" {
    resource_group_name  = "rg-my-terraform-demo"
    storage_account_name = "statefilestoredemo"
    container_name       = "tfstate"
    key                  = "stage.tfstate"
  }
}