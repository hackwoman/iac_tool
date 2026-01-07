variable "namespace" {
  description = "命名空间"
  type        = string
}

variable "smartgate_version" {
  description = "SmartGate版本"
  type        = string
  default     = "3.5.1"
}

variable "bonree_account_id" {
  description = "Bonree账号ID"
  type        = string
  sensitive   = true
}

variable "bonree_upload_url" {
  description = "Bonree数据上报地址"
  type        = string
  default     = "https://oneupload.bonree.com/APM"
}

variable "bonree_auth_token" {
  description = "Bonree下载授权Token"
  type        = string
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

variable "cpu_request" {
  description = "CPU请求"
  type        = string
  default     = "1"
}

variable "cpu_limit" {
  description = "CPU限制"
  type        = string
  default     = "2"
}

variable "memory_request" {
  description = "内存请求"
  type        = string
  default     = "2Gi"
}

variable "memory_limit" {
  description = "内存限制"
  type        = string
  default     = "4Gi"
}

variable "pvc_name" {
  description = "持久存储卷声明名称（可选，如果为空则使用emptyDir）"
  type        = string
  default     = ""
}

