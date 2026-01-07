output "volumes" {
  description = "已创建的存储卷信息"
  value = [
    for vol in var.volumes : {
      name          = vol.name
      size          = vol.size
      storage_class = vol.storage_class
      status        = "created"
    }
  ]
}


