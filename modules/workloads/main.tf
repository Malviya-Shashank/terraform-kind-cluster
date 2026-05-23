# =============================================================================
# Workloads Module — Kubernetes Deployment Management
# =============================================================================
# Manages application deployments. Currently handles the nginx deployment
# matching the existing cluster state. Extend this module to add more
# workloads as needed.
# =============================================================================

# -----------------------------------------------------------------------------
# Nginx Deployment
# -----------------------------------------------------------------------------

resource "kubernetes_deployment_v1" "nginx" {
  count = var.nginx_config != null ? 1 : 0

  metadata {
    name      = "nginx-deployment"
    namespace = var.nginx_config.namespace

    labels = merge(var.common_labels, {
      "app" = "nginx"
    })
  }

  spec {
    replicas = var.nginx_config.replicas

    # Pod selector — must match the template labels
    selector {
      match_labels = {
        "app" = "nginx"
      }
    }

    # Rolling update strategy for zero-downtime deployments
    strategy {
      type = "RollingUpdate"

      rolling_update {
        max_surge       = "25%"
        max_unavailable = "25%"
      }
    }

    # Keep last 10 ReplicaSets for rollback capability
    revision_history_limit = 10

    # Pod template
    template {
      metadata {
        labels = merge(var.common_labels, {
          "app" = "nginx"
        })
      }

      spec {
        # Nginx container
        container {
          name  = "nginx"
          image = var.nginx_config.image

          # Explicitly set pull policy for deterministic behavior
          image_pull_policy = "IfNotPresent"

          port {
            container_port = var.nginx_config.container_port
            protocol       = "TCP"
          }

          # Resource requests and limits — essential for cluster stability
          resources {
            requests = {
              cpu    = var.nginx_config.cpu_request
              memory = var.nginx_config.memory_request
            }
            limits = {
              cpu    = var.nginx_config.cpu_limit
              memory = var.nginx_config.memory_limit
            }
          }

          # Liveness probe — restarts the container if nginx stops responding
          liveness_probe {
            http_get {
              path = "/"
              port = var.nginx_config.container_port
            }
            initial_delay_seconds = 15
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 3
          }

          # Readiness probe — removes pod from service endpoints if not ready
          readiness_probe {
            http_get {
              path = "/"
              port = var.nginx_config.container_port
            }
            initial_delay_seconds = 5
            period_seconds        = 5
            timeout_seconds       = 3
            failure_threshold     = 3
          }
        }

        # Graceful shutdown period
        termination_grace_period_seconds = 30

        # Ensure pods restart on failure
        restart_policy = "Always"
      }
    }
  }

  # Wait for the deployment to fully roll out before marking as complete
  wait_for_rollout = true

  timeouts {
    create = "5m"
    update = "5m"
    delete = "3m"
  }
}
