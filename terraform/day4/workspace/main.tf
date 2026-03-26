variable "storage_config" {
  type = map(object({
    tier             = string
    replication_type = string
    is_hns_enabled   = bool
  }))
  
  default = {
    default = {
      tier             = "Standard"
      replication_type = "LRS"
      is_hns_enabled   = false
    }
    dev = {
      tier             = "Standard"
      replication_type = "LRS"
      is_hns_enabled   = false
    }
    prod = {
      tier             = "Standard"
      replication_type = "LRS"
      is_hns_enabled   = true
    }
  }
}

resource "azurerm_resource_group" "main" {
  # Using the workspace name in the RG helps keep environments separate
  name     = "rg-project-${terraform.workspace}"
  location = "East US" 
}

resource "azurerm_storage_account" "data_store" {
  # Ensures unique names across environments (e.g., stappdev001, stappprod001)
  name                     = "stapp${terraform.workspace}001"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  
  # Dynamic lookup based on active workspace
  account_tier             = var.storage_config[terraform.workspace].tier
  account_replication_type = var.storage_config[terraform.workspace].replication_type
  is_hns_enabled           = var.storage_config[terraform.workspace].is_hns_enabled

  tags = {
    environment = terraform.workspace
    managed_by  = "terraform"
  }
}