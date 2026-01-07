variable "kubeconfig_path" {
  description = "Kubernetes配置文件路径"
  type        = string
  default     = "~/.kube/config"
}

variable "kubeconfig_context" {
  description = "Kubernetes上下文名称"
  type        = string
  default     = ""
}

variable "namespace" {
  description = "目标命名空间"
  type        = string
  default     = "monitoring"
}

variable "target_namespaces" {
  description = "需要监控的命名空间列表"
  type        = list(string)
  default     = ["ns-24maktta"]
}

# Prometheus配置
variable "prometheus_storage_size" {
  description = "Prometheus存储大小"
  type        = string
  default     = "50Gi"
}

variable "prometheus_cpu_request" {
  description = "Prometheus CPU请求"
  type        = string
  default     = "2"
}

variable "prometheus_cpu_limit" {
  description = "Prometheus CPU限制"
  type        = string
  default     = "4"
}

variable "prometheus_memory_request" {
  description = "Prometheus内存请求"
  type        = string
  default     = "4Gi"
}

variable "prometheus_memory_limit" {
  description = "Prometheus内存限制"
  type        = string
  default     = "8Gi"
}

variable "prometheus_retention" {
  description = "Prometheus数据保留时间"
  type        = string
  default     = "15d"
}

variable "prometheus_scrape_interval" {
  description = "Prometheus抓取间隔"
  type        = string
  default     = "30s"
}

variable "prometheus_evaluation_interval" {
  description = "Prometheus评估间隔"
  type        = string
  default     = "15s"
}

# Exporters配置
variable "enable_node_exporter" {
  description = "是否启用node-exporter"
  type        = bool
  default     = true
}

variable "enable_kube_state_metrics" {
  description = "是否启用kube-state-metrics"
  type        = bool
  default     = true
}

variable "enable_cadvisor" {
  description = "是否启用cadvisor"
  type        = bool
  default     = true
}

variable "create_service_account" {
  description = "是否创建ServiceAccount和ClusterRole（如果权限不足，设置为false）"
  type        = bool
  default     = false
}

# Smart Gate配置
variable "enable_smartgate" {
  description = "是否启用Bonree Smart Gate"
  type        = bool
  default     = false
}

variable "smartgate_version" {
  description = "SmartGate版本"
  type        = string
  default     = "3.5.1"
}

variable "bonree_account_id" {
  description = "Bonree账号ID"
  type        = string
  default     = ""
  sensitive   = true
}

variable "bonree_upload_url" {
  description = "Bonree数据上报地址"
  type        = string
  default     = "https://oneupload.bonree.com/APM"
}

variable "bonree_auth_token" {
  description = "Bonree下载授权Token（从下载命令的Authorization header获取）"
  type        = string
  default     = ""
  sensitive   = true
}

variable "network_zone" {
  description = "网络区域"
  type        = string
  default     = "test"
}

variable "env_id" {
  description = "环境ID"
  type        = string
  default     = "default"
}

variable "smartgate_cpu_request" {
  description = "Smart Gate CPU请求"
  type        = string
  default     = "1"
}

variable "smartgate_cpu_limit" {
  description = "Smart Gate CPU限制"
  type        = string
  default     = "2"
}

variable "smartgate_memory_request" {
  description = "Smart Gate内存请求"
  type        = string
  default     = "2Gi"
}

variable "smartgate_memory_limit" {
  description = "Smart Gate内存限制"
  type        = string
  default     = "4Gi"
}

variable "smartgate_pvc_name" {
  description = "Smart Gate持久存储卷声明名称（可选，如果为空则使用emptyDir）"
  type        = string
  default     = ""
}

