output "service_name" {
  description = "Prometheus Service名称"
  value       = kubernetes_service.prometheus.metadata[0].name
}

output "service_port" {
  description = "Prometheus Service端口"
  value       = kubernetes_service.prometheus.spec[0].port[0].port
}

output "deployment_name" {
  description = "Prometheus Deployment名称"
  value       = kubernetes_deployment.prometheus.metadata[0].name
}

