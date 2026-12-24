variable "bootstrap_ssh_cidr" {
  description = "Public IPv4 /32 per location. Needs the keys home, site_a and site_b. Gates both SSH and WireGuard."
  type        = map(string)
}

variable "nsg_name" {
  description = "Name of the network security group."
  type        = string
}

variable "vm_name" {
  description = "Name of the hub (NVA) virtual machine."
  type        = string
}

variable "vm_size" {
  description = "Azure VM size for the hub."
  type        = string
}

variable "admin_user" {
  description = "Linux admin account created on the hub."
  type        = string
}

variable "admin_ssh_public_key_path" {
  description = "Path to the SSH PUBLIC key file installed on the hub. Never point this at a private key."
  type        = string
}

variable "resource_location" {
  description = "Azure region for the network, security and VM resources."
  type        = string
}

