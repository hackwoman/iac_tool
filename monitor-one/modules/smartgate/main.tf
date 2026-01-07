# Bonree Smart Gate模块
# 部署Bonree Smart Gate用于数据上报
# 使用Bonree官方安装脚本方式部署

# Smart Gate ConfigMap（存储安装脚本）
resource "kubernetes_config_map" "smartgate_install_script" {
  metadata {
    name      = "smartgate-install-script"
    namespace = var.namespace
    labels = {
      app     = "smartgate"
      managed = "terraform"
    }
  }

  # 注意：这个ConfigMap不再需要，因为安装脚本直接在容器中执行
}

# Smart Gate Deployment
resource "kubernetes_deployment" "smartgate" {
  metadata {
    name      = "bonree-smartgate"
    namespace = var.namespace
    labels = {
      app     = "smartgate"
      managed = "terraform"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "smartgate"
      }
    }

    template {
      metadata {
        labels = {
          app = "smartgate"
        }
      }

      spec {
        container {
          name  = "smartgate"
          image = "alpine:latest"
          
          command = ["/bin/sh", "-c"]
          args = [
            <<-EOT
              echo "=========================================="
              echo "SmartGate Pod 已创建"
              echo "=========================================="
              echo ""
              echo "安装必要工具..."
              apk add --no-cache bash curl wget procps coreutils
              echo "✅ 工具安装完成（包含coreutils以解决BusyBox cp命令限制）"
              echo ""
              echo "=========================================="
              echo "Pod 准备就绪，等待手动操作"
              echo "=========================================="
              echo ""
              echo "配置信息："
              echo "  账号ID: ${var.bonree_account_id}"
              echo "  上报地址: ${var.bonree_upload_url}"
              echo "  网络区域: ${var.network_zone}"
              echo "  环境ID: ${var.env_id}"
              echo "  版本: ${var.smartgate_version}"
              echo ""
              echo "下载地址:"
              echo "  https://one.bonree.com/agent/down/Bonree-SmartGate-linux-amd64-${var.smartgate_version}.sh"
              echo ""
              echo "共享目录: /shared"
              echo "安装目录: /opt/bonree/smartgate"
              echo ""
              echo "=========================================="
              echo "保持容器运行中..."
              echo "=========================================="
              
              # 保持容器运行
              while true; do
                sleep 3600
              done
            EOT
          ]

          port {
            name           = "http"
            container_port = 8080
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
            name       = "smartgate-data"
            mount_path = "/shared"
            read_only  = false
          }

          # 注意：由于需要手动安装，暂时禁用健康检查
          # 安装完成后可以手动启用
        }

        volume {
          name = "smartgate-data"
          
          dynamic "persistent_volume_claim" {
            for_each = var.pvc_name != "" ? [1] : []
            content {
              claim_name = var.pvc_name
            }
          }
          
          dynamic "empty_dir" {
            for_each = var.pvc_name == "" ? [1] : []
            content {}
          }
        }
      }
    }
  }
}

# Smart Gate Service
resource "kubernetes_service" "smartgate" {
  metadata {
    name      = "smartgate-service"
    namespace = var.namespace
    labels = {
      app     = "smartgate"
      managed = "terraform"
    }
  }

  spec {
    type = "ClusterIP"

    selector = {
      app = "smartgate"
    }

    port {
      name        = "http"
      port        = 8080
      target_port = "http"
      protocol    = "TCP"
    }
  }

  depends_on = [kubernetes_deployment.smartgate]
}

