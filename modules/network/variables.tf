variable "namespace" {
  description = "命名空间"
  type        = string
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
}


