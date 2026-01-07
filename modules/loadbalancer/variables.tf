variable "name" {
  description = "负载均衡器名称"
  type        = string
}

variable "namespace" {
  description = "命名空间"
  type        = string
}

variable "backend_service_1" {
  description = "后端服务1的Service名称"
  type        = string
}

variable "backend_service_2" {
  description = "后端服务2的Service名称"
  type        = string
}

variable "backend_port_1" {
  description = "后端服务1的端口"
  type        = number
  default     = 8080
}

variable "backend_port_2" {
  description = "后端服务2的端口"
  type        = number
  default     = 8080
}

variable "replicas" {
  description = "负载均衡器副本数"
  type        = number
  default     = 1
}

variable "nginx_image" {
  description = "Nginx镜像"
  type        = string
  default     = "nginx:latest"
}

variable "cpu_request" {
  description = "CPU请求"
  type        = string
  default     = "100m"
}

variable "cpu_limit" {
  description = "CPU限制"
  type        = string
  default     = "500m"
}

variable "memory_request" {
  description = "内存请求"
  type        = string
  default     = "128Mi"
}

variable "memory_limit" {
  description = "内存限制"
  type        = string
  default     = "256Mi"
}

variable "esb_service" {
  description = "ESB服务名称（可选，用于添加ESB代理路径）"
  type        = string
  default     = ""
}

variable "esb_port" {
  description = "ESB服务端口"
  type        = number
  default     = 9090
}


