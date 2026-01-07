output "namespace" {
  description = "部署的命名空间"
  value       = var.namespace
}

output "applications" {
  description = "已部署的应用信息"
  value = {
    for app in module.applications.applications : app.name => {
      name      = app.name
      status    = app.status
      endpoints = app.endpoints
    }
  }
}

output "storage_volumes" {
  description = "已创建的存储卷信息"
  value = {
    for vol in module.storage.volumes : vol.name => {
      name         = vol.name
      size         = vol.size
      storage_class = vol.storage_class
      status       = vol.status
    }
  }
}

output "ingress_endpoints" {
  description = "Ingress端点信息"
  value = {
    for ingress in module.network.ingress_rules : ingress.name => {
      host = ingress.host
      path = ingress.path
      url  = "https://${ingress.host}${ingress.path}"
    }
  }
}

