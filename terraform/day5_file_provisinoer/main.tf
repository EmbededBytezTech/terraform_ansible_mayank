provider "azurerm" {
  features {}
}

# 1. Resource Group
resource "azurerm_resource_group" "provisioner_rg" {
  name     = "rg-provisioner-demo-eastus"
  location = "East US"
}

# 2. Networking (VNet, Subnet, Public IP)
resource "azurerm_virtual_network" "main_vnet" {
  name                = "vnet-provisioner-demo"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.provisioner_rg.location
  resource_group_name = azurerm_resource_group.provisioner_rg.name
}

resource "azurerm_subnet" "internal_snet" {
  name                 = "snet-internal"
  resource_group_name  = azurerm_resource_group.provisioner_rg.name
  virtual_network_name = azurerm_virtual_network.main_vnet.name
  address_prefixes     = ["10.0.2.0/24"]
}

resource "azurerm_public_ip" "vm_pip" {
  name                = "pip-webserver"
  location            = azurerm_resource_group.provisioner_rg.location
  resource_group_name = azurerm_resource_group.provisioner_rg.name
  allocation_method   = "Static" # Static is more reliable for provisioners
}

# 3. Security Group (Crucial: Opens Port 22 for SSH)
resource "azurerm_network_security_group" "ssh_nsg" {
  name                = "nsg-allow-ssh"
  location            = azurerm_resource_group.provisioner_rg.location
  resource_group_name = azurerm_resource_group.provisioner_rg.name

  security_rule {
    name                       = "SSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 4. Network Interface
resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-webserver"
  location            = azurerm_resource_group.provisioner_rg.location
  resource_group_name = azurerm_resource_group.provisioner_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.internal_snet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pip.id
  }
}

resource "azurerm_network_interface_security_group_association" "nic_ssh_assoc" {
  network_interface_id      = azurerm_network_interface.vm_nic.id
  network_security_group_id = azurerm_network_security_group.ssh_nsg.id
}

# 5. Virtual Machine with Provisioners
resource "azurerm_linux_virtual_machine" "web_vm" {
  name                = "vm-webserver-linux"
  resource_group_name = azurerm_resource_group.provisioner_rg.name
  location            = azurerm_resource_group.provisioner_rg.location
  size                = "Standard_B1s" # Free tier eligible
  admin_username      = "azureuser"
  network_interface_ids = [
    azurerm_network_interface.vm_nic.id,
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  # --- CONNECTION SETTINGS ---
  connection {
    type        = "ssh"
    user        = "azureuser"
    private_key = file("~/.ssh/id_rsa")
    host        = self.public_ip_address
  }

  # --- FILE PROVISIONER ---
  provisioner "file" {
    source      = "web-config.sh"
    destination = "/tmp/web-config.sh"
  }

  # --- REMOTE-EXEC PROVISIONER ---
  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/web-config.sh",
      "/tmp/web-config.sh"
    ]
  }
}

output "public_ip" {
  value = azurerm_public_ip.vm_pip.ip_address
}