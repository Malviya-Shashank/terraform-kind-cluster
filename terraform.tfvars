# =============================================================================
# Default Variable Values
# =============================================================================
# These values match the current live cluster state as discovered via the
# Kubernetes MCP tools. Modify these to change the desired state.
# =============================================================================

cluster_name   = "app-cluster"
worker_count   = 2
wait_for_ready = true

# Set to true to authenticate using local kubeconfig (required for import / existing clusters).
# Set to false only when Terraform itself creates the cluster from scratch.
use_kubeconfig = true

# Set to true when adopting an existing cluster not created by Terraform.
# The tehcyx/kind provider does not support `terraform import` for clusters,
# so setting this to true skips managing the kind_cluster resource.
adopt_existing = true



namespaces = ["dev", "stg"]

nginx_config = {
  namespace      = "dev"
  replicas       = 3
  image          = "nginx:1.24"
  container_port = 80
  cpu_request    = "250m"
  cpu_limit      = "500m"
  memory_request = "64Mi"
  memory_limit   = "128Mi"
}

common_labels = {
  "managed-by" = "terraform"
  "project"    = "kind-cluster"
}
