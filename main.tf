# =============================================================================
# Root Module — Orchestration
# =============================================================================
# This is the entry point that wires together all sub-modules.
#
# Auth modes for the Kubernetes provider:
#   use_kubeconfig = true  → Uses local kubeconfig (default; required for
#                            `terraform import` against an existing cluster)
#   use_kubeconfig = false → Uses certificate outputs from the cluster module
#                            (used when Terraform itself creates the cluster)
# =============================================================================

# -----------------------------------------------------------------------------
# Provider Configuration
# -----------------------------------------------------------------------------

provider "kind" {}

provider "kubernetes" {
  # When use_kubeconfig=true, authenticate via the local kubeconfig file.
  # This is the default and is required for adopting an existing cluster.
  config_path    = var.use_kubeconfig ? local.kubeconfig_path : null
  config_context = var.use_kubeconfig ? local.full_cluster_name : null

  # When use_kubeconfig=false, authenticate using cluster module cert outputs.
  # Use this mode only when Terraform itself created the cluster from scratch.
  host = var.use_kubeconfig ? null : module.cluster.endpoint

  client_certificate     = var.use_kubeconfig ? null : module.cluster.client_certificate
  client_key             = var.use_kubeconfig ? null : module.cluster.client_key
  cluster_ca_certificate = var.use_kubeconfig ? null : module.cluster.cluster_ca_certificate
}

# -----------------------------------------------------------------------------
# Module: Cluster
# -----------------------------------------------------------------------------

module "cluster" {
  source = "./modules/cluster"

  cluster_name   = var.cluster_name
  node_image     = var.node_image
  worker_count   = var.worker_count
  wait_for_ready = var.wait_for_ready
  adopt_existing = var.adopt_existing
}

# -----------------------------------------------------------------------------
# Module: Namespaces
# -----------------------------------------------------------------------------

module "namespaces" {
  source = "./modules/namespaces"

  namespaces       = var.namespaces
  namespace_labels = local.namespace_labels

  depends_on = [module.cluster]
}

# -----------------------------------------------------------------------------
# Module: Workloads
# -----------------------------------------------------------------------------

module "workloads" {
  source = "./modules/workloads"

  nginx_config  = var.nginx_config
  common_labels = var.common_labels

  depends_on = [module.namespaces]
}
