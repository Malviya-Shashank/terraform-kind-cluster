# =============================================================================
# Root Module Outputs
# =============================================================================
# Key values exported for external tooling, CI/CD, and debugging.
# =============================================================================

# -----------------------------------------------------------------------------
# Cluster Outputs
# -----------------------------------------------------------------------------

output "cluster_name" {
  description = "The full name of the KinD cluster (with kind- prefix)."
  value       = module.cluster.cluster_name
}

output "cluster_endpoint" {
  description = "Kubernetes API server endpoint."
  value       = module.cluster.endpoint
  sensitive   = false
}

output "kubeconfig" {
  description = "The kubeconfig for connecting to the cluster."
  value       = module.cluster.kubeconfig
  sensitive   = true
}

# -----------------------------------------------------------------------------
# Namespace Outputs
# -----------------------------------------------------------------------------

output "namespaces" {
  description = "Map of managed namespace names to their UIDs."
  value       = module.namespaces.namespace_ids
}

# -----------------------------------------------------------------------------
# Workload Outputs
# -----------------------------------------------------------------------------

output "nginx_deployment" {
  description = "Details of the nginx deployment."
  value       = module.workloads.nginx_deployment_info
}
