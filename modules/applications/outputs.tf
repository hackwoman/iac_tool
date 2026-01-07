output "applications" {
  description = "已部署的应用信息"
  value = [
    for app in var.apps : {
      name      = app.name
      status    = "deployed"
      endpoints = [
        for port in app.ports : "${app.name}-svc.${var.namespace}.svc.cluster.local:${port.container_port}"
      ]
    }
  ]
}


