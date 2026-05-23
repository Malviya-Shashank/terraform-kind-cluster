# =============================================================================
# Terraform & Provider Version Constraints
# =============================================================================
# Pinning versions ensures reproducible infrastructure across environments.
# Always test provider upgrades in a non-production environment first.
# =============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "~> 0.11.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.1.0"
    }
  }

  # Local backend for state management.
  # For team environments, consider migrating to a remote backend
  # (e.g., S3 + DynamoDB, Terraform Cloud, or GCS).
  backend "local" {
    path = "terraform.tfstate"
  }
}
