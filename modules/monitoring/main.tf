# 监控模块
# 用于部署和管理监控组件（可选）

resource "kubernetes_config_map" "monitoring_config" {
  metadata {
    name      = "monitoring-config"
    namespace = var.namespace
    labels = {
      managed = "terraform"
    }
  }

  data = {
    scrape_interval = "30s"
    evaluation_interval = "15s"
  }
}

# 可以在这里添加Prometheus、Grafana等监控组件的部署配置
# 示例：使用Helm Chart部署监控栈


