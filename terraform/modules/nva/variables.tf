variable "rg_name" {
  description = "Resource group for the VM."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "snet_id" {
  description = "Subnet the VM network card joins."
  type        = string
}

variable "vm_size" {
  description = "Azure VM size."
  type        = string
}

variable "admin_user" {
  description = "Linux admin account name."
  type        = string
}

variable "ssh_key" {
  description = "Contents of the SSH public key for the admin account."
  type        = string

  sensitive = true
}

variable "vm_name" {
  description = "Virtual machine name."
  type        = string
}

