terraform {
  required_version = ">= 1.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
  }

  # 可选：使用远程后端存储状态
  # backend "s3" {
  #   bucket = "sealos-terraform-state"
  #   key    = "terraform.tfstate"
  #   region = "us-east-1"
  # }
}

# 配置 Kubernetes Provider
provider "kubernetes" {
  config_path    = var.kubeconfig_path
  config_context = var.kubeconfig_context
}

# 配置 Helm Provider
provider "helm" {
  kubernetes {
    config_path    = var.kubeconfig_path
    config_context = var.kubeconfig_context
  }
}

# 调用存储模块（先创建PVC）
module "storage" {
  source = "../modules/storage"

  namespace = var.namespace
  volumes   = var.storage_volumes
}

# 读取HTML文件内容（用于自定义主页）
locals {
  webapp1_html = file("${path.module}/../webapp1/index.html")
  webapp2_html = file("${path.module}/../webapp2/index.html")
  
  # 为应用添加自定义HTML（ESB不使用HTML，使用Node.js服务）
  apps_with_html = [
    for app in var.applications : merge(app, {
      custom_html = app.name == "webapp1" ? local.webapp1_html : (
        app.name == "webapp2" ? local.webapp2_html : null
      )
    })
  ]
}

# 调用应用模块（依赖存储模块，确保PVC先创建）
module "applications" {
  source = "../modules/applications"

  namespace = var.namespace
  apps      = local.apps_with_html

  # 显式依赖存储模块，确保PVC先创建完成
  depends_on = [module.storage]
}

# 调用网络模块
module "network" {
  source = "../modules/network"

  namespace     = var.namespace
  ingress_rules = var.ingress_rules
}

# 调用监控模块（可选）
module "monitoring" {
  source = "../modules/monitoring"
  count  = var.enable_monitoring ? 1 : 0

  namespace = var.namespace
}

# 调用负载均衡器模块（如果配置了）
module "loadbalancer" {
  source = "../modules/loadbalancer"
  count  = var.enable_loadbalancer ? 1 : 0

  name              = var.loadbalancer_name
  namespace         = var.namespace
  backend_service_1 = var.loadbalancer_backend_service_1
  backend_service_2 = var.loadbalancer_backend_service_2
  backend_port_1    = var.loadbalancer_backend_port_1
  backend_port_2    = var.loadbalancer_backend_port_2
  esb_service       = var.loadbalancer_esb_service
  esb_port          = var.loadbalancer_esb_port
  replicas          = var.loadbalancer_replicas
  nginx_image       = var.loadbalancer_nginx_image
  cpu_request       = var.loadbalancer_cpu_request
  cpu_limit         = var.loadbalancer_cpu_limit
  memory_request    = var.loadbalancer_memory_request
  memory_limit      = var.loadbalancer_memory_limit
}

