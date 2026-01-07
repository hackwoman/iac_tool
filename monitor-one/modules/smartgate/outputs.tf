output "deployment_name" {
  description = "Smart Gate Deployment名称"
  value       = kubernetes_deployment.smartgate.metadata[0].name
}

output "account_id" {
  description = "Bonree账号ID"
  value       = var.bonree_account_id
  sensitive   = true
}

output "upload_url" {
  description = "数据上报地址"
  value       = var.bonree_upload_url
}

