# =============================================================================
# Workloads Module — Input Variables
# =============================================================================

variable "nginx_config" {
  description = "Configuration for the nginx deployment. Set to null to skip."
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
  default = null
}

variable "common_labels" {
  description = "Common labels to apply to all workload resources."
  type        = map(string)
  default     = {}
}
