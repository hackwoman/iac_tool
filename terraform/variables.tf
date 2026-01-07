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
  default     = "default"
}

variable "enable_monitoring" {
  description = "是否启用监控"
  type        = bool
  default     = false
}

variable "applications" {
  description = "应用配置列表"
  type = list(object({
    name              = string
    image             = string
    replicas          = number
    cpu_request       = string
    cpu_limit         = string
    memory_request    = string
    memory_limit      = string
    ports             = list(object({
      container_port = number
      protocol       = string
      name           = string
    }))
    env_vars          = map(string)
    enable_ingress    = bool
    ingress_host      = optional(string)
    volume_mounts     = optional(list(object({
      name       = string
      mount_path = string
    })), [])
    custom_html       = optional(string, null)
  }))
  default = []
}

variable "storage_volumes" {
  description = "存储卷配置列表"
  type = list(object({
    name             = string
    size             = string
    storage_class    = string
    access_mode      = string
    volume_type      = string
  }))
  default = []
}

variable "ingress_rules" {
  description = "Ingress规则配置"
  type = list(object({
    name        = string
    host        = string
    path        = string
    service     = string
    port        = number
    tls_enabled = bool
    tls_secret  = optional(string)
  }))
  default = []
}

variable "enable_loadbalancer" {
  description = "是否启用负载均衡器"
  type        = bool
  default     = false
}

variable "loadbalancer_name" {
  description = "负载均衡器名称"
  type        = string
  default     = "nginx-lb"
}

variable "loadbalancer_backend_service_1" {
  description = "负载均衡器后端服务1的Service名称"
  type        = string
  default     = ""
}

variable "loadbalancer_backend_service_2" {
  description = "负载均衡器后端服务2的Service名称"
  type        = string
  default     = ""
}

variable "loadbalancer_backend_port_1" {
  description = "负载均衡器后端服务1的端口"
  type        = number
  default     = 8080
}

variable "loadbalancer_backend_port_2" {
  description = "负载均衡器后端服务2的端口"
  type        = number
  default     = 8080
}

variable "loadbalancer_replicas" {
  description = "负载均衡器副本数"
  type        = number
  default     = 1
}

variable "loadbalancer_nginx_image" {
  description = "负载均衡器Nginx镜像"
  type        = string
  default     = "nginx:latest"
}

variable "loadbalancer_cpu_request" {
  description = "负载均衡器CPU请求"
  type        = string
  default     = "100m"
}

variable "loadbalancer_cpu_limit" {
  description = "负载均衡器CPU限制"
  type        = string
  default     = "500m"
}

variable "loadbalancer_memory_request" {
  description = "负载均衡器内存请求"
  type        = string
  default     = "128Mi"
}

variable "loadbalancer_memory_limit" {
  description = "负载均衡器内存限制"
  type        = string
  default     = "256Mi"
}

variable "loadbalancer_esb_service" {
  description = "负载均衡器ESB服务名称（用于添加ESB代理路径）"
  type        = string
  default     = ""
}

variable "loadbalancer_esb_port" {
  description = "负载均衡器ESB服务端口"
  type        = number
  default     = 9090
}

