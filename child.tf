//resource group

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}


 
resource "azurerm_virtual_network" "vnet" {
  name                = var.azurerm_virtual_network
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]

  depends_on = [azurerm_resource_group.rg]
}

resource "azurerm_subnet" "subnetA" {
  name                 = var.azurerm_subnet
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.azurerm_virtual_network
  address_prefixes     = ["10.0.1.0/24"]
}
resource "azurerm_subnet" "subnetB" {
  name                 = var.azurerm_subnet
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.azurerm_virtual_network
  address_prefixes     = ["10.0.2.0/24"]

  depends_on = [azurerm_virtual_network.vnet]
}

resource "azurerm_network_interface" "nic" {
  name                = var.azurerm_network_interface
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal1"
    subnet_id                     = azurerm_subnet.subnetA.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ip.id
  }

  depends_on = [azurerm_subnet.subnetA]
}

resource "azurerm_public_ip" "public_ip" {
  name                = var.azurerm_public_ip
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"

}

resource "azurerm_network_security_group" "NSG" {
  name                = var.azurerm_network_security_group
  location            = var.location
  resource_group_name = var.resource_group_name
  security_rule {
    name                       = "rdp123"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

}

resource "azurerm_subnet_network_security_group_association" "NGA" {
  subnet_id                 = azurerm_subnet.subnetB.id
  network_security_group_id = azurerm_network_security_group.NSG.id
}




resource "azurerm_windows_virtual_machine" "virtual_machine" {
  name                = var.azurerm_windows_virtual_machine
  resource_group_name = var.resource_group_name 
  location            = var.location
  size                = "Standard_B1s"
  admin_username      = "adminuser"
  admin_password      = "Password1$Password"
  network_interface_ids = [
    azurerm_network_interface.nic.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter"
    version   = "latest"
  }

  depends_on = [
    azurerm_network_interface.nic,
    azurerm_resource_group.rg
  ]

}