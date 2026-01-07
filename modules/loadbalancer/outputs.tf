output "service_name" {
  description = "负载均衡器Service名称"
  value       = kubernetes_service.nginx_lb.metadata[0].name
}

output "service_port" {
  description = "负载均衡器Service端口"
  value       = kubernetes_service.nginx_lb.spec[0].port[0].port
}


