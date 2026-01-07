# Nginx负载均衡器模块
# 用于创建nginx负载均衡器，将流量分发到多个后端服务

# 创建nginx配置ConfigMap
resource "kubernetes_config_map" "nginx_config" {
  metadata {
    name      = "${var.name}-nginx-config"
    namespace = var.namespace
    labels = {
      app     = var.name
      managed = "terraform"
    }
  }

  data = {
    "nginx.conf" = <<-EOT
      # 使用变量强制nginx每次重新解析upstream，避免连接复用
      map $msec $backend_pool {
        default "backend";
      }
      
      upstream backend {
        # 使用轮询算法，确保请求均匀分发
        # 注意：nginx默认会复用upstream连接，即使设置了Connection: close
        # 不设置keepalive指令，使用默认行为（每个worker进程独立连接池）
        # 配合proxy_http_version 1.0和Connection close可以强制关闭连接
        server ${var.backend_service_1}.${var.namespace}.svc.cluster.local:${var.backend_port_1} weight=1 max_fails=3 fail_timeout=30s;
        server ${var.backend_service_2}.${var.namespace}.svc.cluster.local:${var.backend_port_2} weight=1 max_fails=3 fail_timeout=30s;
      }

      %{if var.esb_service != ""}
      upstream esb_backend {
        server ${var.esb_service}.${var.namespace}.svc.cluster.local:${var.esb_port};
      }
      %{endif}

      server {
        listen 80;
        server_name _;

        location / {
          proxy_pass http://backend;
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
          
          # 禁用HTTP keep-alive，确保每次请求都重新选择后端
          proxy_http_version 1.0;
          proxy_set_header Connection "close";
          
          # 添加缓存控制头，防止浏览器缓存
          add_header Cache-Control "no-cache, no-store, must-revalidate" always;
          add_header Pragma "no-cache" always;
          add_header Expires "0" always;
          
          # 健康检查
          proxy_connect_timeout 5s;
          proxy_send_timeout 10s;
          proxy_read_timeout 10s;
        }

        %{if var.esb_service != ""}
        # ESB服务代理路径
        location /api/esb {
          rewrite ^/api/esb/(.*) /api/$1 break;
          rewrite ^/api/esb$ /api/stats break;
          proxy_pass http://esb_backend;
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
          
          # CORS支持
          add_header Access-Control-Allow-Origin * always;
          add_header Access-Control-Allow-Methods "GET, POST, OPTIONS" always;
          add_header Access-Control-Allow-Headers "Content-Type" always;
          
          if ($request_method = 'OPTIONS') {
            return 204;
          }
        }
        %{endif}

        # 健康检查端点
        location /health {
          access_log off;
          return 200 "healthy\n";
          add_header Content-Type text/plain;
        }
      }
    EOT
  }
}

# 创建nginx负载均衡器Deployment
resource "kubernetes_deployment" "nginx_lb" {
  metadata {
    name      = var.name
    namespace = var.namespace
    labels = {
      app     = var.name
      managed = "terraform"
    }
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = {
        app = var.name
      }
    }

    template {
      metadata {
        labels = {
          app = var.name
        }
      }

      spec {
        container {
          name  = "nginx"
          image = var.nginx_image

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

          port {
            container_port = 80
            protocol       = "TCP"
            name           = "http"
          }

          volume_mount {
            name       = "nginx-config"
            mount_path = "/etc/nginx/conf.d"
            read_only  = true
          }
        }

        volume {
          name = "nginx-config"
          config_map {
            name = kubernetes_config_map.nginx_config.metadata[0].name
          }
        }
      }
    }
  }
}

# 创建nginx负载均衡器Service
resource "kubernetes_service" "nginx_lb" {
  metadata {
    name      = "${var.name}-service"
    namespace = var.namespace
    labels = {
      app     = var.name
      managed = "terraform"
    }
  }

  spec {
    selector = {
      app = var.name
    }

    type = "ClusterIP"

    port {
      port        = 80
      target_port = 80
      protocol    = "TCP"
      name        = "http"
    }
  }
}

