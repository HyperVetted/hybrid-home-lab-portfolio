# Virtual network and the single subnet the hub lives in.
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  resource_group_name = var.rg_name
  location            = var.location
  address_space       = var.vnet_cidr
}

resource "azurerm_subnet" "snet" {
  name                 = var.snet_name
  address_prefixes     = var.snet_cidr
  resource_group_name  = var.rg_name
  virtual_network_name = azurerm_virtual_network.vnet.name
}