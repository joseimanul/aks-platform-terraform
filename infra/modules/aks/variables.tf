variable "cluster_name" {
  type        = string
  description = "AKS cluster name."
}

variable "location" {
  type        = string
  description = "Azure region for the AKS cluster."
}

variable "resource_group_name" {
  type        = string
  description = "Name of the resource group where the cluster is deployed."
}

variable "dns_prefix" {
  type        = string
  description = "DNS prefix for the public API server endpoint."
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key used for Linux node access."
}

variable "admin_username" {
  type        = string
  description = "Admin username for the Linux nodes."
  default     = "azureuser"
}

variable "kubernetes_version" {
  type        = string
  description = "Pinned Kubernetes version. Set to null to let Azure pick the default."
  default     = null
}

variable "node_vm_size" {
  type        = string
  description = "VM size for the system node pool."
  default     = "Standard_D4as_v7"
}

variable "node_count" {
  type        = number
  description = "Node count for the system pool."
  default     = 1
}

variable "system_pool_name" {
  type        = string
  description = "System node pool name. Must be lowercase and 12 characters or less."
  default     = "systempool"
}

variable "tags" {
  type        = map(string)
  description = "Resource tags."
  default = {
    environment = "lab"
    managedBy   = "github-actions"
    workload    = "aks-infra-lab"
  }
}
