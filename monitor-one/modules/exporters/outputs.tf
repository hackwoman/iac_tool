output "node_exporter_enabled" {
  description = "node-exporter是否启用"
  value       = var.enable_node_exporter
}

output "kube_state_metrics_enabled" {
  description = "kube-state-metrics是否启用"
  value       = var.enable_kube_state_metrics
}

output "node_exporter_service_name" {
  description = "node-exporter Service名称"
  value       = var.enable_node_exporter ? kubernetes_service.node_exporter[0].metadata[0].name : null
}

output "kube_state_metrics_service_name" {
  description = "kube-state-metrics Service名称"
  value       = var.enable_kube_state_metrics ? kubernetes_service.kube_state_metrics[0].metadata[0].name : null
}

