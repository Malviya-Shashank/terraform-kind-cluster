# =============================================================================
# Input Variables
# =============================================================================
# All configurable values are parameterized here. Defaults match the current
# live cluster state so that initial `terraform plan` shows zero drift.
# =============================================================================

# -----------------------------------------------------------------------------
# Cluster Configuration
# -----------------------------------------------------------------------------

variable "cluster_name" {
  description = "Name of the KinD cluster (without the 'kind-' prefix that KinD automatically adds)."
  type        = string
  default     = "app-cluster"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*$", var.cluster_name))
    error_message = "Cluster name must start with a lowercase letter and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "node_image" {
  description = "KinD node Docker image. Pin this to ensure reproducible cluster versions."
  type        = string
  default     = null # Uses KinD's default image when null
}

variable "worker_count" {
  description = "Number of worker nodes in the cluster."
  type        = number
  default     = 2

  validation {
    condition     = var.worker_count >= 1 && var.worker_count <= 10
    error_message = "Worker count must be between 1 and 10 for a local KinD cluster."
  }
}

variable "wait_for_ready" {
  description = "Whether to wait for the cluster control plane to be ready before proceeding."
  type        = bool
  default     = true
}

variable "use_kubeconfig" {
  description = <<-EOT
    Controls how the Kubernetes provider authenticates:
      true  → Uses local kubeconfig file at ~/.kube/config (default).
              Required when adopting an existing cluster via terraform import.
      false → Uses certificate outputs from the cluster module.
              Use this only when Terraform itself creates the cluster from scratch.
  EOT
  type        = bool
  default     = true
}

variable "adopt_existing" {
  description = <<-EOT
    When true, skips creating the kind_cluster resource.
    Use this when adopting an existing cluster that was not created by Terraform.
    The tehcyx/kind provider does not support terraform import for clusters.
  EOT
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Namespace Configuration
# -----------------------------------------------------------------------------

variable "namespaces" {
  description = "List of custom namespaces to create in the cluster."
  type        = list(string)
  default     = ["dev", "stg"]

  validation {
    condition     = length(var.namespaces) > 0
    error_message = "At least one namespace must be specified."
  }
}

# -----------------------------------------------------------------------------
# Workload Configuration — nginx
# -----------------------------------------------------------------------------

variable "nginx_config" {
  description = "Configuration for the nginx deployment. Set to null to skip deploying nginx."
  type = object({
    namespace      = string
    replicas       = number
    image          = string
    container_port = number
    cpu_request    = string
    cpu_limit      = string
    memory_request = string
    memory_limit   = string
  })
  default = {
    namespace      = "dev"
    replicas       = 3
    image          = "nginx:1.24"
    container_port = 80
    cpu_request    = "250m"
    cpu_limit      = "500m"
    memory_request = "64Mi"
    memory_limit   = "128Mi"
  }

  validation {
    condition     = var.nginx_config == null || var.nginx_config.replicas >= 1
    error_message = "Nginx replicas must be at least 1."
  }
}

# -----------------------------------------------------------------------------
# Common Tags / Labels
# -----------------------------------------------------------------------------

variable "common_labels" {
  description = "Common labels to apply to all managed resources."
  type        = map(string)
  default = {
    "managed-by" = "terraform"
    "project"    = "kind-cluster"
  }
}
