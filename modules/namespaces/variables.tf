# =============================================================================
# Namespaces Module — Input Variables
# =============================================================================

variable "namespaces" {
  description = "List of namespace names to create."
  type        = list(string)
}

variable "namespace_labels" {
  description = "Map of namespace name to its labels."
  type        = map(map(string))
  default     = {}
}
