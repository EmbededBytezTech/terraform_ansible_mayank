# 1. Define the Provider
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# 2. Create a Resource Group
resource "azurerm_resource_group" "rg" {
  name     = "free-tier-rg"
  location = "Southeast Asia" # Check which regions support free tier in your account
}

# 3. Networking Setup (VNet & Subnet)
resource "azurerm_virtual_network" "vnet" {
  name                = "free-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "internal"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
}

# 4. Public IP and Network Interface
# resource "azurerm_public_ip" "pip" {
#   name                = "free-ip"
#   location            = azurerm_resource_group.rg.location
#   resource_group_name = azurerm_resource_group.rg.name
#   allocation_method   = "Dynamic"
# }

resource "azurerm_public_ip" "pip" {
  name                = "free-ip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  
  # Change this to Static
  allocation_method   = "Static"
  
  # Explicitly set SKU to Standard (best practice)
  sku                 = "Standard"
}


resource "azurerm_network_interface" "nic" {
  name                = "free-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

# 5. The Virtual Machine
resource "azurerm_linux_virtual_machine" "vm" {
  name                = "free-linux-vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  
  # CRITICAL: Use a Free-Tier eligible size
  size                = "Standard_D2s_v3" 
  admin_username      = "azureuser"
  
  network_interface_ids = [azurerm_network_interface.nic.id]

  # Simple password auth for testing (Use SSH keys for real projects!)
  admin_password                  = "P@ssw0rd1234!" 
  disable_password_authentication = false

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS" # Standard HDD is cheapest/free eligible
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}