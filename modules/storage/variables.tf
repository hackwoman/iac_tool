variable "namespace" {
  description = "命名空间"
  type        = string
}

variable "volumes" {
  description = "存储卷配置列表"
  type = list(object({
    name          = string
    size          = string
    storage_class = string
    access_mode   = string
    volume_type   = string
  }))
}


