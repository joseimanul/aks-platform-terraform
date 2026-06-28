variable "registry_name" {
  type        = string
  description = "Globally unique Azure Container Registry name. Lowercase letters and numbers only."
}

variable "location" {
  type        = string
  description = "Azure region for the registry."
}

variable "resource_group_name" {
  type        = string
  description = "Name of the resource group where the registry is deployed."
}

variable "acr_pull_principal_id" {
  type        = string
  description = "Object ID of the principal (kubelet identity) to assign the AcrPull role."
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
