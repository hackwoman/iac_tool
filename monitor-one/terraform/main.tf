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

# 调用Prometheus模块
module "prometheus" {
  source = "../modules/prometheus"

  namespace           = var.namespace
  storage_size        = var.prometheus_storage_size
  cpu_request         = var.prometheus_cpu_request
  cpu_limit           = var.prometheus_cpu_limit
  memory_request      = var.prometheus_memory_request
  memory_limit        = var.prometheus_memory_limit
  retention           = var.prometheus_retention
  scrape_interval     = var.prometheus_scrape_interval
  evaluation_interval = var.prometheus_evaluation_interval
  target_namespaces   = var.target_namespaces
}

# 调用Exporters模块
module "exporters" {
  source = "../modules/exporters"

  namespace = var.namespace
  enable_node_exporter = var.enable_node_exporter
  enable_kube_state_metrics = var.enable_kube_state_metrics
  enable_cadvisor = var.enable_cadvisor
  create_service_account = var.create_service_account
}

# 调用Smart Gate模块（如果启用）
module "smartgate" {
  source = "../modules/smartgate"
  count  = var.enable_smartgate ? 1 : 0

  namespace          = var.namespace
  smartgate_version  = var.smartgate_version
  bonree_account_id  = var.bonree_account_id
  bonree_upload_url  = var.bonree_upload_url
  bonree_auth_token  = var.bonree_auth_token
  network_zone       = var.network_zone
  env_id             = var.env_id
  cpu_request        = var.smartgate_cpu_request
  cpu_limit          = var.smartgate_cpu_limit
  memory_request     = var.smartgate_memory_request
  memory_limit       = var.smartgate_memory_limit
  pvc_name           = var.smartgate_pvc_name

  # 依赖Prometheus，确保Prometheus先部署
  depends_on = [module.prometheus]
}

# 注意：Prometheus remote_write配置需要手动添加到prometheus.yml
# 或者通过ConfigMap合并功能实现
# 这里提供一个示例配置，实际使用时需要根据Bonree Smart Gate的API格式调整

