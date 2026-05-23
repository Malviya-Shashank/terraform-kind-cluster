# =============================================================================
# Cluster Module — Input Variables
# =============================================================================

variable "cluster_name" {
  description = "Name of the KinD cluster."
  type        = string
}

variable "node_image" {
  description = "KinD node Docker image. Set to null to use KinD's default."
  type        = string
  default     = null
}

variable "worker_count" {
  description = "Number of worker nodes."
  type        = number
  default     = 2
}

variable "wait_for_ready" {
  description = "Whether to wait for the control plane to be ready."
  type        = bool
  default     = true
}

variable "adopt_existing" {
  description = "If true, skips creating the kind_cluster resource (for existing clusters that cannot be imported)."
  type        = bool
  default     = false
}

