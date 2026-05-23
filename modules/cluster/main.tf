# =============================================================================
# Cluster Module — KinD Cluster Management
# =============================================================================
# Manages the KinD (Kubernetes in Docker) cluster lifecycle.
#
# When adopt_existing = true, the kind_cluster resource is skipped entirely.
# This is the correct mode for existing clusters that cannot be imported
# via `terraform import` (a known limitation of the tehcyx/kind provider).
#
# IMPORTANT: This resource has `prevent_destroy` enabled to protect against
# accidental cluster deletion via `terraform destroy`.
# To intentionally destroy, first remove the lifecycle block.
# =============================================================================

resource "kind_cluster" "this" {
  # Skip creating the cluster when adopting an existing one.
  # The kind provider does not support `terraform import`, so existing clusters
  # must be adopted by simply not managing the kind_cluster resource.
  count = var.adopt_existing ? 0 : 1
  name           = var.cluster_name
  node_image     = var.node_image
  wait_for_ready = var.wait_for_ready

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    # Control Plane Node
    node {
      role = "control-plane"
    }

    # Worker Nodes — dynamically generated based on worker_count
    dynamic "node" {
      for_each = range(var.worker_count)
      content {
        role = "worker"
      }
    }
  }

  lifecycle {
    # Safety guard: prevent accidental cluster destruction.
    # Remove this block ONLY if you intentionally want to destroy the cluster.
    prevent_destroy = true
  }
}
