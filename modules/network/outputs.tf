output "ingress_rules" {
  description = "已创建的Ingress规则"
  value = [
    for rule in var.ingress_rules : {
      name = rule.name
      host = rule.host
      path = rule.path
      url  = "https://${rule.host}${rule.path}"
    }
  ]
}


