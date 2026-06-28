resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version

  sku_tier = "Free"

  identity {
    type = "SystemAssigned"
  }

  linux_profile {
    admin_username = var.admin_username

    ssh_key {
      key_data = var.ssh_public_key
    }
  }

  default_node_pool {
    name            = var.system_pool_name
    node_count      = var.node_count
    vm_size         = var.node_vm_size
    os_sku          = "AzureLinux"
    os_disk_size_gb = 30
    type            = "VirtualMachineScaleSets"
  }

  api_server_access_profile {
    authorized_ip_ranges = []
  }

  role_based_access_control_enabled = true

  tags = var.tags
}
