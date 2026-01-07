output "prometheus_service_name" {
  description = "Prometheus Service名称"
  value       = module.prometheus.service_name
}

output "prometheus_service_port" {
  description = "Prometheus Service端口"
  value       = module.prometheus.service_port
}

output "prometheus_access_command" {
  description = "访问Prometheus的命令"
  value       = "kubectl port-forward -n ${var.namespace} svc/${module.prometheus.service_name} 9090:${module.prometheus.service_port}"
}

output "smartgate_deployment_name" {
  description = "Smart Gate Deployment名称（如果启用）"
  value       = var.enable_smartgate ? module.smartgate[0].deployment_name : null
}

output "smartgate_upload_url" {
  description = "Smart Gate数据上报地址（如果启用）"
  value       = var.enable_smartgate ? module.smartgate[0].upload_url : null
}

output "node_exporter_enabled" {
  description = "node-exporter是否启用"
  value       = var.enable_node_exporter
}

output "kube_state_metrics_enabled" {
  description = "kube-state-metrics是否启用"
  value       = var.enable_kube_state_metrics
}

