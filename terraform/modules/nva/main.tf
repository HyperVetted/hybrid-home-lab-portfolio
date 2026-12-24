# The hub VM (network virtual appliance) with its static public and private IPs.
# WireGuard and the Linux firewall are set up on the VM itself, not by Terraform.
resource "azurerm_linux_virtual_machine" "nva" {
  name                  = var.vm_name
  resource_group_name   = var.rg_name
  location              = var.location
  size                  = var.vm_size
  network_interface_ids = [azurerm_network_interface.nic.id]
  admin_username        = var.admin_user
  admin_ssh_key {
    username   = var.admin_user
    public_key = var.ssh_key
  }
  disable_password_authentication = true
  os_disk {
    name                 = "nva-disk"
    disk_size_gb         = 30
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    offer     = "ubuntu-26_04-lts"
    version   = "latest"
    sku       = "server"
    publisher = "Canonical"
  }
}

resource "azurerm_public_ip" "pip" {
  name                = "nva-pip"
  resource_group_name = var.rg_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic" {
  name                = "nva-nic"
  resource_group_name = var.rg_name
  location            = var.location
  ip_configuration {
    name                          = "nva-nic-ipconfig"
    subnet_id                     = var.snet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.50.1.4"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }

}
