location            = "eastus2"
resource_group_name = "rg-aks-infra-lab-dev"
cluster_name        = "aks-infra-lab-dev"
acr_name            = "joseaksinfralabdev"
dns_prefix          = "aks-infra-lab-dev"
admin_username      = "azureuser"
kubernetes_version  = "1.35.1"
node_vm_size        = "Standard_D4as_v7"
node_count          = 1
system_pool_name    = "systempool"

tags = {
  environment = "dev"
  managedBy   = "github-actions"
  workload    = "aks-infra-lab"
}
