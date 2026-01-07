# Monitor-ONE 部署指南

## 前置要求

1. **Kubernetes集群**：已配置kubectl访问权限
2. **Terraform**：版本 >= 1.0
3. **存储类**：集群需要有可用的StorageClass（用于Prometheus PVC）

## 快速部署

### 1. 配置变量

编辑 `terraform/monitor-plan.tfvars`：

```hcl
# 基本配置
namespace = "monitoring"
target_namespaces = ["ns-24maktta"]

# Prometheus配置
prometheus_storage_size = "50Gi"
prometheus_cpu_request = "2"
prometheus_memory_request = "4Gi"

# Exporters配置
enable_node_exporter = true
enable_kube_state_metrics = true

# Bonree Smart Gate（可选）
enable_smartgate = false
# bonree_api_url = "https://api.bonree.com/v1/metrics"
# bonree_api_key = "YOUR_API_KEY"
```

### 2. 部署

```bash
# 方式1：使用部署脚本（推荐）
./deploy.sh

# 方式2：手动部署
cd terraform
terraform init
terraform plan -var-file=monitor-plan.tfvars
terraform apply -var-file=monitor-plan.tfvars
```

### 3. 验证部署

```bash
# 查看Pod状态
kubectl get pods -n monitoring

# 查看Service
kubectl get svc -n monitoring

# 访问Prometheus UI
kubectl port-forward -n monitoring svc/prometheus-service 9090:9090
# 然后访问 http://localhost:9090
```

## 组件说明

### Prometheus
- **Service**: `prometheus-service:9090`
- **访问**: `kubectl port-forward -n monitoring svc/prometheus-service 9090:9090`
- **存储**: 50GB PVC

### node-exporter
- **Service**: `node-exporter:9100`
- **部署方式**: DaemonSet（每个节点一个实例）

### kube-state-metrics
- **Service**: `kube-state-metrics:8080`
- **部署方式**: Deployment（单副本）

### Bonree Smart Gate（可选）
- **Service**: `smartgate-service:8080`
- **配置**: 需要Bonree API地址和密钥

## 配置Prometheus抓取应用指标

### 方式1：通过Pod Annotation

在应用的Deployment中添加Annotation：

```yaml
metadata:
  annotations:
    prometheus.io/scrape: "true"
    prometheus.io/port: "9113"  # nginx-exporter端口
    prometheus.io/path: "/metrics"
```

### 方式2：修改Prometheus配置

编辑 `config/prometheus/prometheus.yml`，添加自定义抓取任务。

## 启用Bonree Smart Gate

1. 获取Bonree ONE平台API信息
2. 编辑 `terraform/monitor-plan.tfvars`：

```hcl
enable_smartgate = true
bonree_api_url = "https://api.bonree.com/v1/metrics"
bonree_api_key = "YOUR_API_KEY"
```

3. 重新部署：

```bash
terraform apply -var-file=monitor-plan.tfvars
```

4. 配置Prometheus remote_write

编辑 `config/prometheus/prometheus.yml`，取消注释remote_write部分：

```yaml
remote_write:
  - url: "http://smartgate-service.monitoring.svc.cluster.local:8080/api/v1/write"
    queue_config:
      max_samples_per_send: 1000
      max_shards: 200
      capacity: 10000
```

然后重新应用配置：

```bash
kubectl delete configmap prometheus-config -n monitoring
terraform apply -var-file=monitor-plan.tfvars
```

## 故障排查

### Prometheus无法启动

1. 检查PVC是否创建成功：
   ```bash
   kubectl get pvc -n monitoring
   ```

2. 检查Pod日志：
   ```bash
   kubectl logs -n monitoring deployment/prometheus
   ```

### 无法抓取指标

1. 检查Service Discovery：
   - 访问Prometheus UI: http://localhost:9090/targets
   - 查看抓取目标状态

2. 检查Pod Annotation：
   ```bash
   kubectl get pod <pod-name> -n <namespace> -o yaml | grep prometheus.io
   ```

### node-exporter无法访问

1. 检查DaemonSet状态：
   ```bash
   kubectl get daemonset -n monitoring
   ```

2. 检查Service：
   ```bash
   kubectl get svc node-exporter -n monitoring
   ```

## 卸载

```bash
cd terraform
terraform destroy -var-file=monitor-plan.tfvars
```

**注意**：卸载会删除所有监控组件，但不会删除已收集的数据（如果PVC被保留）。

## 下一步

1. 配置告警规则（已包含在alerts.yml中）
2. 创建监控仪表盘
3. 集成Bonree ONE平台
4. 配置应用层监控（nginx-exporter等）

