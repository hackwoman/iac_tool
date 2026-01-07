# Kubernetes 监控平台方案 - Bonree ONE 集成

## 一、方案概述

### 1.1 目标
构建一个完整的Kubernetes监控平台，实时监控以下资源指标：
- **Pod监控**：CPU、内存、网络、存储使用情况
- **Service监控**：请求量、响应时间、错误率、连接数
- **Network监控**：网络流量、延迟、丢包率、带宽使用

### 1.2 架构设计

```
┌─────────────────────────────────────────────────────────────┐
│                    Bonree ONE 可观测平台                      │
│              (数据可视化、告警、分析)                          │
└───────────────────────┬─────────────────────────────────────┘
                        │ HTTPS/API
                        │
┌───────────────────────▼─────────────────────────────────────┐
│              Bonree Smart Gate (数据网关)                     │
│  - 接收Prometheus指标                                        │
│  - 数据格式转换                                              │
│  - 数据上报到ONE平台                                          │
└───────────────────────┬─────────────────────────────────────┘
                        │ HTTP/HTTPS
                        │
┌───────────────────────▼─────────────────────────────────────┐
│          Kubernetes 集群 (ns-24maktta)                        │
│                                                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Prometheus Server (指标收集与存储)                    │   │
│  │  - 抓取间隔: 30s                                      │   │
│  │  - 数据保留: 15天                                     │   │
│  └───────────────┬───────────────────────────────────────┘   │
│                  │ 抓取指标                                  │
│  ┌───────────────▼───────────────────────────────────────┐   │
│  │  Prometheus Exporters (指标暴露)                       │   │
│  │  ├─ node-exporter (节点资源)                           │   │
│  │  ├─ kube-state-metrics (K8s资源状态)                   │   │
│  │  ├─ cadvisor (容器指标)                                │   │
│  │  └─ kubelet metrics (Pod/Service指标)                  │   │
│  └───────────────────────────────────────────────────────┘   │
│                                                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  应用层监控 (自定义指标)                               │   │
│  │  ├─ webapp1/webapp2 (Nginx metrics)                  │   │
│  │  ├─ esb1 (Node.js metrics)                            │   │
│  │  └─ nginx-lb (负载均衡器指标)                          │   │
│  └───────────────────────────────────────────────────────┘   │
└───────────────────────────────────────────────────────────────┘
```

## 二、监控指标清单

### 2.1 Pod 监控指标

#### CPU 指标
- `container_cpu_usage_seconds_total` - CPU使用时间（秒）
- `container_cpu_usage_rate` - CPU使用率（%）
- `container_cpu_limit` - CPU限制
- `container_cpu_request` - CPU请求

#### 内存指标
- `container_memory_usage_bytes` - 内存使用量（字节）
- `container_memory_working_set_bytes` - 工作集内存
- `container_memory_limit_bytes` - 内存限制
- `container_memory_request_bytes` - 内存请求
- `container_memory_cache` - 缓存内存

#### 网络指标
- `container_network_receive_bytes_total` - 接收字节数
- `container_network_transmit_bytes_total` - 发送字节数
- `container_network_receive_packets_total` - 接收包数
- `container_network_transmit_packets_total` - 发送包数
- `container_network_receive_errors_total` - 接收错误数
- `container_network_transmit_errors_total` - 发送错误数

#### 存储指标
- `container_fs_usage_bytes` - 文件系统使用量
- `container_fs_limit_bytes` - 文件系统限制
- `container_fs_reads_bytes_total` - 读取字节数
- `container_fs_writes_bytes_total` - 写入字节数

#### Pod 状态指标
- `kube_pod_status_phase` - Pod阶段（Pending/Running/Succeeded/Failed）
- `kube_pod_status_ready` - Pod就绪状态
- `kube_pod_container_status_restarts_total` - 重启次数
- `kube_pod_container_status_waiting_reason` - 等待原因

### 2.2 Service 监控指标

#### 请求指标
- `nginx_http_requests_total` - HTTP请求总数
- `nginx_http_request_duration_seconds` - 请求持续时间
- `nginx_http_request_size_bytes` - 请求大小
- `nginx_http_response_size_bytes` - 响应大小

#### 状态码指标
- `nginx_http_requests_total{status="2xx"}` - 2xx状态码数量
- `nginx_http_requests_total{status="3xx"}` - 3xx状态码数量
- `nginx_http_requests_total{status="4xx"}` - 4xx状态码数量
- `nginx_http_requests_total{status="5xx"}` - 5xx状态码数量

#### 连接指标
- `nginx_connections_active` - 活跃连接数
- `nginx_connections_reading` - 读取连接数
- `nginx_connections_writing` - 写入连接数
- `nginx_connections_waiting` - 等待连接数

#### Service 状态指标
- `kube_service_info` - Service信息
- `kube_service_spec_type` - Service类型
- `kube_service_status_load_balancer_ingress` - 负载均衡入口

### 2.3 Network 监控指标

#### 网络流量指标
- `node_network_receive_bytes_total` - 节点接收字节数
- `node_network_transmit_bytes_total` - 节点发送字节数
- `node_network_receive_packets_total` - 节点接收包数
- `node_network_transmit_packets_total` - 节点发送包数

#### 网络错误指标
- `node_network_receive_errs_total` - 接收错误数
- `node_network_transmit_errs_total` - 发送错误数
- `node_network_receive_drop_total` - 接收丢包数
- `node_network_transmit_drop_total` - 发送丢包数

#### 网络延迟指标
- `probe_http_duration_seconds` - HTTP探测延迟
- `probe_tcp_duration_seconds` - TCP探测延迟

#### DNS 指标
- `coredns_dns_requests_total` - DNS请求总数
- `coredns_dns_responses_total` - DNS响应总数
- `coredns_dns_responses_total{rcode="NXDOMAIN"}` - NXDOMAIN响应

## 三、技术选型

### 3.1 指标收集
- **Prometheus**: 作为指标收集和存储的核心组件
- **node-exporter**: 收集节点级别的系统指标
- **kube-state-metrics**: 收集Kubernetes资源状态指标
- **cadvisor**: 收集容器级别的资源使用指标
- **kubelet metrics**: 通过kubelet API收集Pod指标

### 3.2 应用层监控
- **Nginx Exporter**: 收集Nginx（webapp1, webapp2, nginx-lb）的指标
- **Node.js Exporter**: 收集ESB Node.js应用的指标（可选）
- **自定义指标**: 通过应用内埋点收集业务指标

### 3.3 数据上报
- **Bonree Smart Gate**: 作为数据网关，接收Prometheus指标并上报到Bonree ONE平台
- **Remote Write**: 使用Prometheus的remote_write功能将数据推送到Smart Gate

## 四、部署架构

### 4.1 组件清单

| 组件 | 类型 | 副本数 | 资源需求 | 说明 |
|------|------|--------|----------|------|
| Prometheus | Deployment | 1 | 2C/4G | 指标收集与存储 |
| node-exporter | DaemonSet | 1/node | 0.1C/0.1G | 节点指标采集 |
| kube-state-metrics | Deployment | 1 | 0.5C/0.5G | K8s资源状态 |
| cadvisor | DaemonSet | 1/node | 0.2C/0.3G | 容器指标采集 |
| nginx-exporter | Sidecar | 1/pod | 0.05C/0.05G | Nginx指标采集 |
| Bonree Smart Gate | Deployment | 1 | 1C/2G | 数据网关 |

### 4.2 命名空间
- 监控组件部署在独立的命名空间：`monitoring` 或 `ns-24maktta`（与业务应用同命名空间）

### 4.3 服务发现
- 使用Kubernetes Service Discovery自动发现Pod和Service
- 通过Label Selector筛选需要监控的资源

## 五、Bonree Smart Gate 集成方案

### 5.1 Smart Gate 部署方式

#### 方式1：集群内部署（推荐）
- 在Kubernetes集群内部署Smart Gate
- Prometheus通过remote_write将数据推送到Smart Gate
- Smart Gate将数据上报到Bonree ONE平台

#### 方式2：集群外部署
- Smart Gate部署在集群外部
- 通过Service或Ingress暴露Smart Gate服务
- Prometheus通过外部地址访问Smart Gate

### 5.2 数据流

```
Prometheus → remote_write → Smart Gate → Bonree ONE Platform
```

### 5.3 配置要点

1. **Prometheus remote_write配置**
   ```yaml
   remote_write:
     - url: "http://bonree-smartgate:8080/api/v1/write"
       queue_config:
         max_samples_per_send: 1000
         max_shards: 200
         capacity: 10000
   ```

2. **Smart Gate配置**
   - 接收端口：8080
   - 上报地址：Bonree ONE平台API地址
   - 认证信息：API Key或Token

3. **数据格式**
   - 支持Prometheus格式
   - 支持OpenTelemetry格式（可选）

## 六、实施步骤

### 阶段1：基础监控部署
1. 部署Prometheus Server
2. 部署node-exporter (DaemonSet)
3. 部署kube-state-metrics
4. 配置Prometheus Service Discovery
5. 验证指标采集

### 阶段2：应用层监控
1. 为Nginx Pod添加nginx-exporter sidecar
2. 为ESB Pod添加Node.js metrics endpoint
3. 配置Prometheus抓取应用指标
4. 验证应用指标采集

### 阶段3：Bonree集成
1. 部署Bonree Smart Gate
2. 配置Prometheus remote_write
3. 配置Smart Gate连接Bonree ONE平台
4. 验证数据上报

### 阶段4：优化与告警
1. 配置告警规则
2. 创建监控仪表盘
3. 性能优化
4. 文档完善

## 七、资源需求估算

### 7.1 计算资源
- Prometheus: 2 CPU核心, 4GB内存, 50GB存储
- node-exporter: 0.1 CPU核心/节点, 0.1GB内存/节点
- kube-state-metrics: 0.5 CPU核心, 0.5GB内存
- cadvisor: 0.2 CPU核心/节点, 0.3GB内存/节点
- Smart Gate: 1 CPU核心, 2GB内存

### 7.2 存储需求
- Prometheus数据保留15天：约20-50GB（取决于指标数量）
- 建议使用PVC持久化存储

## 八、监控指标采集配置示例

### 8.1 Prometheus Service Discovery配置

```yaml
scrape_configs:
  # 抓取Kubernetes Pod指标
  - job_name: 'kubernetes-pods'
    kubernetes_sd_configs:
      - role: pod
        namespaces:
          names:
            - ns-24maktta
    relabel_configs:
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_scrape]
        action: keep
        regex: true
      - source_labels: [__meta_kubernetes_pod_annotation_prometheus_io_path]
        action: replace
        target_label: __metrics_path__
        regex: (.+)
      - source_labels: [__address__, __meta_kubernetes_pod_annotation_prometheus_io_port]
        action: replace
        regex: ([^:]+)(?::\d+)?;(\d+)
        replacement: $1:$2
        target_label: __address__
      - action: labelmap
        regex: __meta_kubernetes_pod_label_(.+)
      - source_labels: [__meta_kubernetes_namespace]
        action: replace
        target_label: kubernetes_namespace
      - source_labels: [__meta_kubernetes_pod_name]
        action: replace
        target_label: kubernetes_pod_name

  # 抓取Kubernetes Service指标
  - job_name: 'kubernetes-services'
    kubernetes_sd_configs:
      - role: service
        namespaces:
          names:
            - ns-24maktta
    relabel_configs:
      - source_labels: [__meta_kubernetes_service_annotation_prometheus_io_scrape]
        action: keep
        regex: true

  # 抓取node-exporter
  - job_name: 'node-exporter'
    kubernetes_sd_configs:
      - role: endpoints
    relabel_configs:
      - source_labels: [__meta_kubernetes_endpoints_name]
        action: keep
        regex: node-exporter

  # 抓取kube-state-metrics
  - job_name: 'kube-state-metrics'
    static_configs:
      - targets: ['kube-state-metrics:8080']
```

### 8.2 告警规则示例

```yaml
groups:
  - name: pod_alerts
    rules:
      - alert: PodHighCPUUsage
        expr: rate(container_cpu_usage_seconds_total[5m]) > 0.8
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Pod CPU使用率过高"
          description: "Pod {{ $labels.pod }} CPU使用率超过80%"

      - alert: PodHighMemoryUsage
        expr: container_memory_usage_bytes / container_memory_limit_bytes > 0.9
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Pod 内存使用率过高"
          description: "Pod {{ $labels.pod }} 内存使用率超过90%"

      - alert: PodCrashLooping
        expr: rate(kube_pod_container_status_restarts_total[15m]) > 0
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "Pod 频繁重启"
          description: "Pod {{ $labels.pod }} 在15分钟内重启次数 > 0"
```

## 九、后续优化方向

1. **指标优化**
   - 根据实际需求调整采集间隔
   - 删除不必要的指标，减少存储压力
   - 使用Recording Rules预计算常用指标

2. **存储优化**
   - 配置数据压缩
   - 调整数据保留策略
   - 考虑使用Thanos进行长期存储

3. **性能优化**
   - 优化Prometheus查询性能
   - 使用Prometheus Federation进行分片
   - 优化remote_write配置

4. **功能扩展**
   - 集成日志收集（ELK/Loki）
   - 集成链路追踪（Jaeger/Tempo）
   - 集成APM（应用性能监控）

## 十、风险评估与应对

### 10.1 风险点
1. **资源消耗**：监控组件可能占用较多资源
   - 应对：合理配置资源限制，使用资源配额

2. **数据丢失**：网络故障导致数据上报失败
   - 应对：配置本地存储缓冲，支持重试机制

3. **性能影响**：指标采集可能影响应用性能
   - 应对：使用合适的采集间隔，避免过度采集

### 10.2 监控监控系统
- 监控Prometheus自身的健康状态
- 监控Smart Gate的连接状态
- 监控数据上报成功率

## 十一、参考资料

- [Prometheus官方文档](https://prometheus.io/docs/)
- [Kubernetes监控最佳实践](https://kubernetes.io/docs/tasks/debug/debug-cluster/resource-metrics-pipeline/)
- [Bonree ONE平台文档](https://www.bonree.com/)
- [Prometheus Remote Write规范](https://prometheus.io/docs/prometheus/latest/configuration/configuration/#remote_write)

