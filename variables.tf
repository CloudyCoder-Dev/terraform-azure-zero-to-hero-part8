variable "location" {
  default = "Canada Central"
}

variable "resource_group_name" {
  default = "rg-part8-demo"
}

variable "key_vault_name" {}

variable "vm_name" {
  default = "vm-part8"
}

variable "admin_username" {
  default = "azureuser"
}

variable "instance_count" {
  default = 2
}
