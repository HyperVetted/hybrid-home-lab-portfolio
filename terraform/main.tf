# Hub network for the lab: resource group, then network, firewall rules (NSG) and VM.
# Copy terraform.tfvars.example to terraform.tfvars and fill in your own values.
# The resource group region is fixed here; the other resources use var.resource_location.

resource "azurerm_resource_group" "project_rg" {
  name     = "rg-vpn-lab"
  location = "eastus"
}

module "network" {
  source = "./modules/network"

  rg_name   = azurerm_resource_group.project_rg.name
  vnet_name = "vpn-vnet"
  location  = var.resource_location
  vnet_cidr = ["10.50.0.0/16"]

  snet_name = "vpn-snet"
  snet_cidr = ["10.50.1.0/24"]

}

module "security" {
  source = "./modules/security"

  bootstrap_ssh_cidr = [
    var.bootstrap_ssh_cidr["home"],
    var.bootstrap_ssh_cidr["site_a"],
    var.bootstrap_ssh_cidr["site_b"]
  ]
  rg_name  = azurerm_resource_group.project_rg.name
  snet_id  = module.network.snet_id
  location = var.resource_location
  nsg_name = var.nsg_name

}

module "nva" {
  source = "./modules/nva"

  vm_name    = var.vm_name
  vm_size    = var.vm_size
  rg_name    = azurerm_resource_group.project_rg.name
  snet_id    = module.network.snet_id
  ssh_key    = file(var.admin_ssh_public_key_path)
  admin_user = var.admin_user
  location   = var.resource_location

}