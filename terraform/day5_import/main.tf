resource "azurerm_resource_group" "import_demo" {
  name     = "terraform_import_demo"
  location = "East US"
}

# import {
#   to = azurerm_resource_group.import_demo
#   id = "/subscriptions/d727ee72-f0f9-4b72-9a63-f524c632f43f/resourceGroups/terraform_import_demo"
# }