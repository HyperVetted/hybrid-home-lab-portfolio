variable "rg_name" {
  description = "Resource group to create the network in."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "vnet_cidr" {
  description = "Address ranges of the virtual network."
  type        = list(string)
}

variable "snet_cidr" {
  description = "Address ranges of the subnet."
  type        = list(string)
}

variable "vnet_name" {
  description = "Virtual network name."
  type        = string
}

variable "snet_name" {
  description = "Subnet name."
  type        = string
}