# 网络管理模块
# 用于管理Sealos平台上的网络配置和Ingress规则

resource "kubernetes_ingress_v1" "ingress" {
  for_each = {
    for rule in var.ingress_rules : rule.name => rule
  }

  metadata {
    name      = each.value.name
    namespace = var.namespace
    labels = {
      managed = "terraform"
    }
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    }
  }

  spec {
    ingress_class_name = "nginx"

    dynamic "tls" {
      for_each = each.value.tls_enabled ? [1] : []
      content {
        hosts       = [each.value.host]
        secret_name = each.value.tls_secret != null ? each.value.tls_secret : "${each.value.name}-tls"
      }
    }

    rule {
      host = each.value.host
      http {
        path {
          path      = each.value.path
          path_type = "Prefix"
          backend {
            service {
              name = each.value.service
              port {
                number = each.value.port
              }
            }
          }
        }
      }
    }
  }
}


