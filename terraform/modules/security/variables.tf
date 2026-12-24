variable "rg_name" {
  description = "Resource group for the security group."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "snet_id" {
  description = "Subnet the security group is attached to."
  type        = string
}

variable "bootstrap_ssh_cidr" {
  description = "Source addresses allowed to reach SSH (22) and WireGuard (51820)."
  type        = list(string)
}

variable "nsg_name" {
  description = "Network security group name."
  type        = string
}