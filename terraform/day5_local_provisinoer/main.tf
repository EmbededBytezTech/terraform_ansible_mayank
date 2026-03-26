
resource "azurerm_resource_group" "primary_rg" {
  name     = "rg-cloud-automation-prod-eastus"
  location = "East US"
}

resource "azurerm_storage_account" "data_archive" {
  name                     = "stcloudautoprod${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.primary_rg.name
  location                 = azurerm_resource_group.primary_rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}


resource "null_resource" "init_storage_config" {
  triggers = {
    storage_id = azurerm_storage_account.data_archive.id
  }

  provisioner "local-exec" {
    command = "az storage container create --name app-deployment-logs --account-name ${azurerm_storage_account.data_archive.name} --auth-mode login"
  }

  depends_on = [azurerm_storage_account.data_archive]
}