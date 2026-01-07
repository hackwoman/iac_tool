# Exporters模块
# 部署各种指标导出器

# node-exporter (DaemonSet)
resource "kubernetes_daemonset" "node_exporter" {
  count = var.enable_node_exporter ? 1 : 0

  metadata {
    name      = "node-exporter"
    namespace = var.namespace
    labels = {
      app     = "node-exporter"
      managed = "terraform"
    }
  }

  spec {
    selector {
      match_labels = {
        app = "node-exporter"
      }
    }

    template {
      metadata {
        labels = {
          app = "node-exporter"
        }
        annotations = {
          "prometheus.io/scrape" = "true"
          "prometheus.io/port"   = "9100"
        }
      }

      spec {
        container {
          name  = "node-exporter"
          image = "prom/node-exporter:v1.6.1"

          args = [
            "--path.procfs=/host/proc",
            "--path.sysfs=/host/sys",
            "--path.rootfs=/rootfs",
            "--collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($$|/)"
          ]

          port {
            name           = "metrics"
            container_port = 9100
            protocol       = "TCP"
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "100Mi"
            }
            limits = {
              cpu    = "200m"
              memory = "200Mi"
            }
          }

          volume_mount {
            name       = "proc"
            mount_path = "/host/proc"
            read_only  = true
          }

          volume_mount {
            name       = "sys"
            mount_path = "/host/sys"
            read_only  = true
          }

          volume_mount {
            name       = "root"
            mount_path = "/rootfs"
            read_only  = true
          }
        }

        volume {
          name = "proc"
          host_path {
            path = "/proc"
          }
        }

        volume {
          name = "sys"
          host_path {
            path = "/sys"
          }
        }

        volume {
          name = "root"
          host_path {
            path = "/"
          }
        }

        toleration {
          effect   = "NoSchedule"
          operator = "Exists"
        }
      }
    }
  }
}

# node-exporter Service
resource "kubernetes_service" "node_exporter" {
  count = var.enable_node_exporter ? 1 : 0

  metadata {
    name      = "node-exporter"
    namespace = var.namespace
    labels = {
      app     = "node-exporter"
      managed = "terraform"
    }
  }

  spec {
    type = "ClusterIP"

    selector = {
      app = "node-exporter"
    }

    port {
      name        = "metrics"
      port        = 9100
      target_port = "metrics"
      protocol    = "TCP"
    }
  }

  depends_on = [kubernetes_daemonset.node_exporter]
}

# kube-state-metrics Deployment
resource "kubernetes_deployment" "kube_state_metrics" {
  count = var.enable_kube_state_metrics ? 1 : 0

  metadata {
    name      = "kube-state-metrics"
    namespace = var.namespace
    labels = {
      app     = "kube-state-metrics"
      managed = "terraform"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "kube-state-metrics"
      }
    }

    template {
      metadata {
        labels = {
          app = "kube-state-metrics"
        }
        annotations = {
          "prometheus.io/scrape" = "true"
          "prometheus.io/port"   = "8080"
        }
      }

      spec {
        # 如果创建了ServiceAccount则使用，否则使用默认的
        service_account_name = var.create_service_account && var.enable_kube_state_metrics ? kubernetes_service_account.kube_state_metrics[0].metadata[0].name : null

        container {
          name  = "kube-state-metrics"
          image = "registry.k8s.io/kube-state-metrics/kube-state-metrics:v2.9.2"

          port {
            name           = "http-metrics"
            container_port = 8080
            protocol       = "TCP"
          }

          port {
            name           = "telemetry"
            container_port = 8081
            protocol       = "TCP"
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/healthz"
              port = "http-metrics"
            }
            initial_delay_seconds = 5
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 3
          }

          readiness_probe {
            http_get {
              path = "/"
              port = "http-metrics"
            }
            initial_delay_seconds = 5
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 3
          }
        }
      }
    }
  }
}

# kube-state-metrics ServiceAccount
# 注意：如果权限不足，可以注释掉ServiceAccount和RBAC资源
# 使用默认的ServiceAccount
resource "kubernetes_service_account" "kube_state_metrics" {
  count = var.enable_kube_state_metrics && var.create_service_account ? 1 : 0

  metadata {
    name      = "kube-state-metrics"
    namespace = var.namespace
    labels = {
      app     = "kube-state-metrics"
      managed = "terraform"
    }
  }
}

# kube-state-metrics ClusterRole
# 注意：只有当create_service_account=true时才创建ClusterRole
resource "kubernetes_cluster_role" "kube_state_metrics" {
  count = var.enable_kube_state_metrics && var.create_service_account ? 1 : 0

  metadata {
    name = "kube-state-metrics"
    labels = {
      managed = "terraform"
    }
  }

  rule {
    api_groups = [""]
    resources  = ["configmaps", "secrets", "nodes", "pods", "services", "resourcequotas", "replicationcontrollers", "limitranges", "persistentvolumeclaims", "persistentvolumes", "namespaces", "endpoints"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["statefulsets", "daemonsets", "deployments", "replicasets"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["batch"]
    resources  = ["cronjobs", "jobs"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["autoscaling"]
    resources  = ["horizontalpodautoscalers"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["authentication.k8s.io"]
    resources  = ["tokenreviews"]
    verbs      = ["create"]
  }

  rule {
    api_groups = ["authorization.k8s.io"]
    resources  = ["subjectaccessreviews"]
    verbs      = ["create"]
  }

  rule {
    api_groups = ["policy"]
    resources  = ["poddisruptionbudgets"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["certificates.k8s.io"]
    resources  = ["certificatesigningrequests"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["storage.k8s.io"]
    resources  = ["storageclasses", "volumeattachments"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["admissionregistration.k8s.io"]
    resources  = ["mutatingwebhookconfigurations", "validatingwebhookconfigurations"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["networkpolicies", "ingresses"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["coordination.k8s.io"]
    resources  = ["leases"]
    verbs      = ["list", "watch"]
  }
}

# kube-state-metrics ClusterRoleBinding
# 只有当create_service_account=true时才创建
resource "kubernetes_cluster_role_binding" "kube_state_metrics" {
  count = var.enable_kube_state_metrics && var.create_service_account && length(kubernetes_cluster_role.kube_state_metrics) > 0 && length(kubernetes_service_account.kube_state_metrics) > 0 ? 1 : 0

  metadata {
    name = "kube-state-metrics"
    labels = {
      managed = "terraform"
    }
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.kube_state_metrics[0].metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.kube_state_metrics[0].metadata[0].name
    namespace = var.namespace
  }
}

# kube-state-metrics Service
resource "kubernetes_service" "kube_state_metrics" {
  count = var.enable_kube_state_metrics ? 1 : 0

  metadata {
    name      = "kube-state-metrics"
    namespace = var.namespace
    labels = {
      app     = "kube-state-metrics"
      managed = "terraform"
    }
  }

  spec {
    type = "ClusterIP"

    selector = {
      app = "kube-state-metrics"
    }

    port {
      name        = "http-metrics"
      port        = 8080
      target_port = "http-metrics"
      protocol    = "TCP"
    }

    port {
      name        = "telemetry"
      port        = 8081
      target_port = "telemetry"
      protocol    = "TCP"
    }
  }

  depends_on = [kubernetes_deployment.kube_state_metrics]
}

# 注意：cadvisor通常通过kubelet metrics API访问，不需要单独部署
# 如果需要单独部署cadvisor，可以取消下面的注释

# resource "kubernetes_daemonset" "cadvisor" {
#   count = var.enable_cadvisor ? 1 : 0
#   # ... cadvisor配置
# }

