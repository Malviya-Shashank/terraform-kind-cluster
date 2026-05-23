# =============================================================================
# Cluster Module — Provider Requirements
# =============================================================================
# Sub-modules must declare their own provider requirements when using
# non-hashicorp providers to avoid Terraform defaulting to hashicorp/<name>.
# =============================================================================

terraform {
  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "~> 0.11.0"
    }
  }
}
