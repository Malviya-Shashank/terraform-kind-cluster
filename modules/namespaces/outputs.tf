# =============================================================================
# Namespaces Module — Outputs
# =============================================================================

output "namespace_ids" {
  description = "Map of namespace names to their Kubernetes UIDs."
  value = {
    for name, ns in kubernetes_namespace_v1.this : name => ns.metadata[0].uid
  }
}

output "namespace_names" {
  description = "List of managed namespace names."
  value       = [for name, ns in kubernetes_namespace_v1.this : ns.metadata[0].name]
}
