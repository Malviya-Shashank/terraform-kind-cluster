# =============================================================================
# Workloads Module — Outputs
# =============================================================================

output "nginx_deployment_info" {
  description = "Summary of the nginx deployment."
  value = var.nginx_config != null ? {
    name      = kubernetes_deployment_v1.nginx[0].metadata[0].name
    namespace = kubernetes_deployment_v1.nginx[0].metadata[0].namespace
    replicas  = var.nginx_config.replicas
    image     = var.nginx_config.image
  } : null
}
