module "child_module" {
  source                          = "../child_module"
  azurerm_virtual_network         = var.azurerm_virtual_network
  azurerm_subnet                  = var.azurerm_subnet
  azurerm_network_interface       = var.azurerm_network_interface
  azurerm_public_ip               = var.azurerm_public_ip
  azurerm_windows_virtual_machine = var.azurerm_windows_virtual_machine
  resource_group_name             = var.resource_group_name
  location                        = var.location
  azurerm_network_security_group  = var.azurerm_network_security_group


}