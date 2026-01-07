variable "namespace" {
  description = "命名空间"
  type        = string
}

variable "apps" {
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
}


