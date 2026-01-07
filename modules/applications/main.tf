# 应用部署模块
# 用于管理Sealos平台上的应用部署

# 为每个应用创建ConfigMap存储自定义HTML
resource "kubernetes_config_map" "app_html" {
  for_each = {
    for app in var.apps : app.name => app
    if app.custom_html != null && app.custom_html != ""
  }

  metadata {
    name      = "${each.value.name}-html"
    namespace = var.namespace
    labels = {
      app     = each.value.name
      managed = "terraform"
    }
  }

  data = {
    "index.html" = each.value.custom_html
  }
}

# 为ESB创建ConfigMap存储Node.js计数服务
resource "kubernetes_config_map" "esb_counter" {
  for_each = {
    for app in var.apps : app.name => app
    if app.name == "esb1" && app.image == "node:18-alpine"
  }

  metadata {
    name      = "${each.value.name}-counter"
    namespace = var.namespace
    labels = {
      app     = each.value.name
      managed = "terraform"
    }
  }

  data = {
    "counter-server.js" = file("${path.module}/../../esb1/counter-server.js")
    "index.html"        = file("${path.module}/../../esb1/index.html")
  }
}

resource "kubernetes_deployment" "app" {
  for_each = {
    for app in var.apps : app.name => app
  }

  metadata {
    name      = each.value.name
    namespace = var.namespace
    labels = {
      app     = each.value.name
      managed = "terraform"
    }
  }

  spec {
    replicas = each.value.replicas

    selector {
      match_labels = {
        app = each.value.name
      }
    }

    template {
      metadata {
        labels = {
          app = each.value.name
        }
      }

      spec {
        container {
          name  = each.value.name
          image = each.value.image

          # ESB使用Node.js时，设置启动命令
          command = each.value.name == "esb1" && each.value.image == "node:18-alpine" ? ["node", "/app/counter-server.js"] : null

          resources {
            requests = {
              cpu    = each.value.cpu_request
              memory = each.value.memory_request
            }
            limits = {
              cpu    = each.value.cpu_limit
              memory = each.value.memory_limit
            }
          }

          dynamic "port" {
            for_each = each.value.ports
            content {
              container_port = port.value.container_port
              protocol       = port.value.protocol
              name           = port.value.name
            }
          }

          dynamic "env" {
            for_each = each.value.env_vars
            content {
              name  = env.key
              value = env.value
            }
          }

          dynamic "volume_mount" {
            for_each = each.value.volume_mounts != null ? each.value.volume_mounts : []
            content {
              name       = volume_mount.value.name
              mount_path = volume_mount.value.mount_path
            }
          }

          # 挂载自定义HTML（如果配置了，用于nginx）
          dynamic "volume_mount" {
            for_each = each.value.custom_html != null && each.value.custom_html != "" && each.value.image != "node:18-alpine" ? [1] : []
            content {
              name       = "${each.value.name}-html"
              mount_path = "/usr/share/nginx/html"
              read_only  = true
            }
          }

          # ESB挂载Node.js服务文件
          dynamic "volume_mount" {
            for_each = each.value.name == "esb1" && each.value.image == "node:18-alpine" ? [1] : []
            content {
              name       = "${each.value.name}-counter"
              mount_path = "/app"
              read_only  = false
            }
          }
        }

        # 添加volume定义，引用PVC
        dynamic "volume" {
          for_each = each.value.volume_mounts != null ? each.value.volume_mounts : []
          content {
            name = volume.value.name
            persistent_volume_claim {
              claim_name = volume.value.name
            }
          }
        }

        # 添加volume定义，引用ConfigMap（自定义HTML）
        dynamic "volume" {
          for_each = each.value.custom_html != null && each.value.custom_html != "" && each.value.image != "node:18-alpine" ? [1] : []
          content {
            name = "${each.value.name}-html"
            config_map {
              name = kubernetes_config_map.app_html[each.key].metadata[0].name
            }
          }
        }

        # ESB挂载Node.js服务ConfigMap
        dynamic "volume" {
          for_each = each.value.name == "esb1" && each.value.image == "node:18-alpine" ? [1] : []
          content {
            name = "${each.value.name}-counter"
            config_map {
              name = kubernetes_config_map.esb_counter[each.key].metadata[0].name
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "app" {
  for_each = {
    for app in var.apps : app.name => app
  }

  metadata {
    name      = "${each.value.name}-svc"
    namespace = var.namespace
    labels = {
      app     = each.value.name
      managed = "terraform"
    }
  }

  spec {
    selector = {
      app = each.value.name
    }

    type = "ClusterIP"

    dynamic "port" {
      for_each = each.value.ports
      content {
        port        = port.value.container_port
        # nginx镜像默认监听80端口，如果容器端口是8080，target_port应该是80
        # 但如果使用nginx镜像且配置了监听8080，则使用container_port
        target_port = port.value.container_port == 8080 && each.value.image == "nginx:latest" ? 80 : port.value.container_port
        protocol    = port.value.protocol
        name        = port.value.name
      }
    }
  }
}


