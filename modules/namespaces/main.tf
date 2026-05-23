# =============================================================================
# Namespaces Module — Kubernetes Namespace Management
# =============================================================================
# Creates and manages custom namespaces using `for_each` for a DRY,
# scalable approach. Add or remove namespaces by simply updating the
# `namespaces` variable — no code changes needed.
# =============================================================================

resource "kubernetes_namespace_v1" "this" {
  for_each = toset(var.namespaces)

  metadata {
    name = each.value

    labels = lookup(var.namespace_labels, each.value, {})
  }

  # Wait for the default service account to be created in each namespace.
  # This prevents race conditions when deploying workloads immediately after.
  wait_for_default_service_account = true
}
