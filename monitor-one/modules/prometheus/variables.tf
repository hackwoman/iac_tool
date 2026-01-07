variable "namespace" {
  description = "命名空间"
  type        = string
}

variable "create_namespace" {
  description = "是否创建命名空间"
  type        = bool
  default     = true
}

variable "storage_size" {
  description = "存储大小"
  type        = string
  default     = "50Gi"
}

variable "cpu_request" {
  description = "CPU请求"
  type        = string
  default     = "2"
}

variable "cpu_limit" {
  description = "CPU限制"
  type        = string
  default     = "4"
}

variable "memory_request" {
  description = "内存请求"
  type        = string
  default     = "4Gi"
}

variable "memory_limit" {
  description = "内存限制"
  type        = string
  default     = "8Gi"
}

variable "retention" {
  description = "数据保留时间"
  type        = string
  default     = "15d"
}

variable "scrape_interval" {
  description = "抓取间隔"
  type        = string
  default     = "30s"
}

variable "evaluation_interval" {
  description = "评估间隔"
  type        = string
  default     = "15s"
}

variable "target_namespaces" {
  description = "需要监控的命名空间列表"
  type        = list(string)
  default     = []
}

