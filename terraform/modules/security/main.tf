# Azure firewall (NSG) for the subnet. Both inbound rules use the same allow-list.
# The SSH rule is meant to be temporary (bootstrap administration).
resource "azurerm_network_security_group" "nsg" {
  name                = var.nsg_name
  location            = var.location
  resource_group_name = var.rg_name
  security_rule {
    name                       = "allow-wireguard"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "51820"
    source_address_prefixes    = var.bootstrap_ssh_cidr
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "allow-bootstrap_ssh"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefixes    = var.bootstrap_ssh_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "association" {
  subnet_id                 = var.snet_id
  network_security_group_id = azurerm_network_security_group.nsg.id
}