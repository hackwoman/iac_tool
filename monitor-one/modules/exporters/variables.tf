variable "namespace" {
  description = "命名空间"
  type        = string
}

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
  description = "是否启用cadvisor（通过kubelet metrics API访问，通常不需要单独部署）"
  type        = bool
  default     = true
}

variable "create_service_account" {
  description = "是否创建ServiceAccount（如果权限不足，设置为false）"
  type        = bool
  default     = false
}

