terraform {
  required_version = ">= 1.7"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  # The workflow uses an existing az login session on the self-hosted runner.
  # No service principal environment variables are needed.
  use_cli = true
}

data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

module "aks" {
  source = "./modules/aks"

  cluster_name        = var.cluster_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  dns_prefix          = var.dns_prefix
  ssh_public_key      = var.ssh_public_key
  admin_username      = var.admin_username
  kubernetes_version  = var.kubernetes_version == "" ? null : var.kubernetes_version
  node_vm_size        = var.node_vm_size
  node_count          = var.node_count
  system_pool_name    = var.system_pool_name
  tags                = var.tags
}

module "acr" {
  source = "./modules/acr"

  registry_name         = var.acr_name
  location              = data.azurerm_resource_group.main.location
  resource_group_name   = data.azurerm_resource_group.main.name
  acr_pull_principal_id = module.aks.kubelet_identity_object_id
  tags                  = var.tags
}
