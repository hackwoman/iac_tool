# Monitor-ONE 监控平台

Kubernetes监控平台，集成Bonree ONE可观测平台。

## 项目结构

```
monitor-one/
├── terraform/              # Terraform主配置
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── monitor-plan.tfvars
├── modules/                # Terraform模块
│   ├── monitoring/        # 监控主模块
│   ├── prometheus/        # Prometheus模块
│   ├── exporters/         # Exporters模块
│   └── smartgate/         # Bonree Smart Gate模块
├── config/                # 配置文件
│   ├── prometheus/        # Prometheus配置
│   ├── exporters/         # Exporters配置
│   └── smartgate/         # Smart Gate配置
└── README.md
```

## 快速开始

### 1. 配置变量

编辑 `terraform/monitor-plan.tfvars`，设置：
- namespace: 目标命名空间
- bonree_api_url: Bonree ONE平台API地址
- bonree_api_key: Bonree API密钥

### 2. 部署监控平台

```bash
cd terraform
terraform init
terraform plan -var-file=monitor-plan.tfvars
terraform apply -var-file=monitor-plan.tfvars
```

### 3. 验证部署

```bash
# 检查Pod状态
kubectl get pods -n <namespace>

# 访问Prometheus UI
kubectl port-forward -n <namespace> svc/prometheus-service 9090:9090
# 然后访问 http://localhost:9090
```

## 组件说明

### Prometheus
- 指标收集与存储
- 服务发现
- 告警规则评估

### Exporters
- node-exporter: 节点指标
- kube-state-metrics: K8s资源状态
- cadvisor: 容器指标
- nginx-exporter: Nginx指标

### Bonree Smart Gate
- 数据网关
- 接收Prometheus remote_write
- 上报到Bonree ONE平台

## 监控指标

- Pod: CPU、内存、网络、存储
- Service: 请求量、响应时间、错误率
- Network: 流量、延迟、丢包率

## 文档

- [监控方案规划](../MONITORING_PLAN.md)
- [架构设计](../MONITORING_ARCHITECTURE.md)
- [实施计划](../MONITORING_IMPLEMENTATION.md)

