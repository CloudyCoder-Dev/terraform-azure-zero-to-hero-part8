provider "azurerm" {
  features {}
}

provider "random" {}

data "azurerm_client_config" "current" {}

# ------------------------
# Generate VM password
# ------------------------
resource "random_password" "vm_password" {
  length  = 14
  special = true
}

# ------------------------
# Resource Group
# ------------------------
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# ------------------------
# Network Module (count inside)
# ------------------------
module "network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  instance_count      = var.instance_count
}

# ------------------------
# Key Vault Module (for_each inside)
# ------------------------
module "keyvault" {
  source              = "./modules/keyvault"
  name                = var.key_vault_name
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  object_id           = data.azurerm_client_config.current.object_id

  secrets = {
    "vm-admin-password" = random_password.vm_password.result
    "app-secret"        = "my-app-secret"
    "db-password"       = "dbpass123"
  }
}

# ------------------------
# Read password from Key Vault
# ------------------------
data "azurerm_key_vault_secret" "vm_pass" {
  name         = "vm-admin-password"
  key_vault_id = module.keyvault.key_vault_id

  depends_on = [module.keyvault]
}

# ------------------------
# VM Module
# ------------------------
module "vm" {
  source              = "./modules/vm"
  name                = var.vm_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.location
  admin_username      = var.admin_username
  admin_password      = data.azurerm_key_vault_secret.vm_pass.value
  nic_id              = module.network.nic_ids[0]
}
