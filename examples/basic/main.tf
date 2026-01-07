# 基础示例配置
# 展示如何使用本IaC项目部署一个简单的Web应用

terraform {
  required_version = ">= 1.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

module "sealos_resources" {
  source = "../../terraform"

  namespace = "default"

  applications = [
    {
      name           = "nginx-demo"
      image          = "nginx:alpine"
      replicas       = 2
      cpu_request    = "100m"
      cpu_limit      = "200m"
      memory_request = "64Mi"
      memory_limit   = "128Mi"
      ports = [
        {
          container_port = 80
          protocol       = "TCP"
          name           = "http"
        }
      ]
      env_vars = {
        ENV = "demo"
      }
      enable_ingress = true
      ingress_host   = "demo.example.com"
      volume_mounts  = []
    }
  ]

  storage_volumes = []

  ingress_rules = [
    {
      name        = "nginx-demo-ingress"
      host        = "demo.example.com"
      path        = "/"
      service     = "nginx-demo-svc"
      port        = 80
      tls_enabled = false
    }
  ]

  enable_monitoring = false
}

output "application_url" {
  value = "http://demo.example.com"
}


