# =============================================================================
# Local Values
# =============================================================================
# Computed values derived from input variables. Using locals avoids repeating
# expressions and makes the configuration easier to maintain.
# =============================================================================

locals {
  # The full cluster name as it appears in kubeconfig (KinD prefixes with "kind-")
  full_cluster_name = "kind-${var.cluster_name}"

  # Default kubeconfig path
  kubeconfig_path = pathexpand("~/.kube/config")

  # Merge common labels with environment-specific labels
  namespace_labels = {
    for ns in var.namespaces : ns => merge(
      var.common_labels,
      {
        "environment" = ns
      }
    )
  }
}
