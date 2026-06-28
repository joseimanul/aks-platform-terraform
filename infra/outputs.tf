output "cluster_id" {
  description = "Resource ID of the AKS cluster."
  value       = module.aks.cluster_id
}

output "cluster_name" {
  description = "Name of the AKS cluster."
  value       = module.aks.cluster_name
}

output "cluster_fqdn" {
  description = "FQDN of the AKS API server."
  value       = module.aks.cluster_fqdn
}

output "node_resource_group" {
  description = "Auto-generated resource group that holds AKS node resources."
  value       = module.aks.node_resource_group
}

output "kubelet_identity_object_id" {
  description = "Object ID of the kubelet managed identity."
  value       = module.aks.kubelet_identity_object_id
}

output "acr_name" {
  description = "Name of the Azure Container Registry."
  value       = module.acr.registry_name
}

output "acr_login_server" {
  description = "Login server URL of the Azure Container Registry."
  value       = module.acr.login_server
}
