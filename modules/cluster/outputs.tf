# =============================================================================
# Cluster Module — Outputs
# =============================================================================
# When adopt_existing = true, the kind_cluster resource has count = 0,
# so all outputs return null. The Kubernetes provider (in kubeconfig mode)
# does not need these values in that case.
# =============================================================================

output "cluster_name" {
  description = "The name of the KinD cluster."
  value       = length(kind_cluster.this) > 0 ? kind_cluster.this[0].name : var.cluster_name
}

output "endpoint" {
  description = "Kubernetes API server endpoint."
  value       = length(kind_cluster.this) > 0 ? kind_cluster.this[0].endpoint : null
}

output "client_certificate" {
  description = "Client certificate for authenticating to the cluster."
  value       = length(kind_cluster.this) > 0 ? kind_cluster.this[0].client_certificate : null
  sensitive   = true
}

output "client_key" {
  description = "Client key for authenticating to the cluster."
  value       = length(kind_cluster.this) > 0 ? kind_cluster.this[0].client_key : null
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "CA certificate for verifying the cluster's API server."
  value       = length(kind_cluster.this) > 0 ? kind_cluster.this[0].cluster_ca_certificate : null
  sensitive   = true
}

output "kubeconfig" {
  description = "Full kubeconfig content for the cluster."
  value       = length(kind_cluster.this) > 0 ? kind_cluster.this[0].kubeconfig : null
  sensitive   = true
}
