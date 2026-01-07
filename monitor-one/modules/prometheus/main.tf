# Prometheus模块
# 部署Prometheus Server用于指标收集和存储

# 注意：不创建命名空间，使用已存在的命名空间
# 如果命名空间不存在，需要手动创建或使用有权限的命名空间

# 注意：不使用PVC，数据直接保存在Pod内（使用emptyDir）
# 如果需要持久化存储，可以后续添加PVC

# Prometheus ConfigMap
resource "kubernetes_config_map" "prometheus_config" {
  metadata {
    name      = "prometheus-config"
    namespace = var.namespace
    labels = {
      app     = "prometheus"
      managed = "terraform"
    }
  }

  data = {
    "prometheus.yml" = templatefile("${path.module}/../../config/prometheus/prometheus.yml", {
      scrape_interval     = var.scrape_interval
      evaluation_interval = var.evaluation_interval
      target_namespaces   = var.target_namespaces
    })
    "alerts.yml" = file("${path.module}/../../config/prometheus/alerts.yml")
  }

  # 使用已存在的命名空间，不依赖命名空间资源
}

# Prometheus Deployment
resource "kubernetes_deployment" "prometheus" {
  metadata {
    name      = "prometheus"
    namespace = var.namespace
    labels = {
      app     = "prometheus"
      managed = "terraform"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "prometheus"
      }
    }

    template {
      metadata {
        labels = {
          app = "prometheus"
        }
        annotations = {
          "prometheus.io/scrape" = "true"
          "prometheus.io/port"    = "9090"
        }
      }

      spec {
        container {
          name  = "prometheus"
          image = "prom/prometheus:v2.45.0"

          args = [
            "--config.file=/etc/prometheus/prometheus.yml",
            "--storage.tsdb.path=/prometheus",
            "--storage.tsdb.retention.time=${var.retention}",
            "--web.console.libraries=/usr/share/prometheus/console_libraries",
            "--web.console.templates=/usr/share/prometheus/consoles",
            "--web.enable-lifecycle",
            "--storage.tsdb.retention.size=50GB"
          ]

          port {
            name           = "web"
            container_port = 9090
            protocol       = "TCP"
          }

          resources {
            requests = {
              cpu    = var.cpu_request
              memory = var.memory_request
            }
            limits = {
              cpu    = var.cpu_limit
              memory = var.memory_limit
            }
          }

          volume_mount {
            name       = "config"
            mount_path = "/etc/prometheus"
            read_only  = true
          }

          volume_mount {
            name       = "storage"
            mount_path = "/prometheus"
          }

          liveness_probe {
            http_get {
              path = "/-/healthy"
              port = "web"
            }
            initial_delay_seconds = 30
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 3
          }

          readiness_probe {
            http_get {
              path = "/-/ready"
              port = "web"
            }
            initial_delay_seconds = 30
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 3
          }
        }

        volume {
          name = "config"
          config_map {
            name = kubernetes_config_map.prometheus_config.metadata[0].name
          }
        }

        volume {
          name = "storage"
          empty_dir {
            size_limit = var.storage_size
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_config_map.prometheus_config
  ]
}

# Prometheus Service
resource "kubernetes_service" "prometheus" {
  metadata {
    name      = "prometheus-service"
    namespace = var.namespace
    labels = {
      app     = "prometheus"
      managed = "terraform"
    }
  }

  spec {
    type = "ClusterIP"

    selector = {
      app = "prometheus"
    }

    port {
      name        = "web"
      port        = 9090
      target_port = "web"
      protocol    = "TCP"
    }
  }

  depends_on = [kubernetes_deployment.prometheus]
}

