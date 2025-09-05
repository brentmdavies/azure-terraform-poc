output "aks_cluster_name" {
  value = module.aks.aks_cluster_name
}

output "kubeconfig" {
  value = module.aks.kubeconfig
  description = "Kubeconfig content (sensitive)"
  sensitive = true
}
