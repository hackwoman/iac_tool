# 监控平台实施计划

## 实施阶段

### 阶段1：基础监控部署（预计2-3天）

#### 1.1 部署Prometheus Server
- [ ] 创建Prometheus Deployment
- [ ] 创建Prometheus Service
- [ ] 创建Prometheus PVC（50GB）
- [ ] 配置Prometheus ConfigMap
- [ ] 配置Service Discovery
- [ ] 验证Prometheus运行状态

#### 1.2 部署基础Exporters
- [ ] 部署node-exporter (DaemonSet)
- [ ] 部署kube-state-metrics
- [ ] 部署cadvisor（或使用kubelet metrics）
- [ ] 配置Prometheus抓取规则
- [ ] 验证指标采集

#### 1.3 测试验证
- [ ] 访问Prometheus UI验证指标
- [ ] 测试PromQL查询
- [ ] 验证指标完整性

### 阶段2：应用层监控（预计2-3天）

#### 2.1 Nginx监控
- [ ] 为webapp1添加nginx-exporter sidecar
- [ ] 为webapp2添加nginx-exporter sidecar
- [ ] 为nginx-lb添加nginx-exporter sidecar
- [ ] 配置Nginx stub_status模块
- [ ] 配置Prometheus抓取Nginx指标
- [ ] 验证Nginx指标采集

#### 2.2 ESB监控
- [ ] 为esb1添加metrics endpoint
- [ ] 实现Node.js metrics收集
- [ ] 配置Prometheus抓取ESB指标
- [ ] 验证ESB指标采集

#### 2.3 自定义指标
- [ ] 定义业务指标（如ESB访问计数）
- [ ] 实现指标暴露接口
- [ ] 配置Prometheus抓取
- [ ] 验证自定义指标

### 阶段3：Bonree Smart Gate集成（预计1-2天）

#### 3.1 Smart Gate部署
- [ ] 获取Bonree ONE平台API信息
- [ ] 创建Smart Gate Deployment
- [ ] 创建Smart Gate Service
- [ ] 配置Smart Gate连接信息
- [ ] 验证Smart Gate运行状态

#### 3.2 Prometheus集成
- [ ] 配置Prometheus remote_write
- [ ] 配置数据过滤规则
- [ ] 测试数据上报
- [ ] 验证Bonree ONE平台数据接收

#### 3.3 数据验证
- [ ] 在Bonree ONE平台查看指标
- [ ] 验证指标完整性
- [ ] 验证数据实时性
- [ ] 测试数据查询

### 阶段4：告警与可视化（预计2-3天）

#### 4.1 告警规则
- [ ] 定义Pod告警规则
- [ ] 定义Service告警规则
- [ ] 定义Network告警规则
- [ ] 配置告警通知
- [ ] 测试告警触发

#### 4.2 仪表盘创建
- [ ] 在Bonree ONE平台创建仪表盘
- [ ] 配置Pod监控面板
- [ ] 配置Service监控面板
- [ ] 配置Network监控面板
- [ ] 配置业务监控面板

#### 4.3 文档完善
- [ ] 编写监控使用文档
- [ ] 编写告警处理文档
- [ ] 编写故障排查文档

## Terraform模块结构

```
modules/monitoring/
├── main.tf              # 主要资源定义
├── variables.tf         # 变量定义
├── outputs.tf          # 输出定义
├── prometheus.tf       # Prometheus配置
├── exporters.tf        # Exporters配置
├── smartgate.tf        # Smart Gate配置
└── alerts.tf           # 告警规则配置
```

## 配置文件结构

```
project/
├── monitoring/
│   ├── prometheus/
│   │   ├── prometheus.yml          # Prometheus主配置
│   │   ├── alerts.yml              # 告警规则
│   │   └── recording-rules.yml     # Recording规则
│   ├── exporters/
│   │   ├── node-exporter.yml       # node-exporter配置
│   │   └── nginx-exporter.yml      # nginx-exporter配置
│   └── smartgate/
│       └── config.yml              # Smart Gate配置
└── terraform/
    └── resource-plan-monitoring.tfvars  # 监控配置变量
```

## 关键配置示例

### Prometheus配置

```yaml
global:
  scrape_interval: 30s
  evaluation_interval: 15s
  external_labels:
    cluster: 'k8s-cluster'
    environment: 'production'

scrape_configs:
  - job_name: 'kubernetes-pods'
    kubernetes_sd_configs:
      - role: pod
        namespaces:
          names:
            - ns-24maktta

  - job_name: 'node-exporter'
    kubernetes_sd_configs:
      - role: endpoints

  - job_name: 'kube-state-metrics'
    static_configs:
      - targets: ['kube-state-metrics:8080']

remote_write:
  - url: 'http://smartgate-service:8080/api/v1/write'
    queue_config:
      max_samples_per_send: 1000
      max_shards: 200
      capacity: 10000
```

### Smart Gate配置

```yaml
server:
  port: 8080
  host: 0.0.0.0

bonree:
  api_url: "https://api.bonree.com/v1/metrics"
  api_key: "${BONREE_API_KEY}"
  batch_size: 1000
  flush_interval: 30s
  timeout: 10s

logging:
  level: info
```

## 验证清单

### 基础监控验证
- [ ] Prometheus UI可访问
- [ ] node-exporter指标可查询
- [ ] kube-state-metrics指标可查询
- [ ] cadvisor指标可查询

### 应用监控验证
- [ ] webapp1 Nginx指标可查询
- [ ] webapp2 Nginx指标可查询
- [ ] nginx-lb指标可查询
- [ ] esb1指标可查询

### Bonree集成验证
- [ ] Smart Gate运行正常
- [ ] Prometheus remote_write成功
- [ ] Bonree ONE平台收到数据
- [ ] 指标数据完整准确

### 告警验证
- [ ] 告警规则加载成功
- [ ] 告警可以正常触发
- [ ] 告警通知正常发送

## 资源需求汇总

| 组件 | CPU | 内存 | 存储 | 副本数 |
|------|-----|------|------|--------|
| Prometheus | 2C | 4G | 50GB | 1 |
| node-exporter | 0.1C/node | 0.1G/node | - | 1/node |
| kube-state-metrics | 0.5C | 0.5G | - | 1 |
| cadvisor | 0.2C/node | 0.3G/node | - | 1/node |
| nginx-exporter | 0.05C/pod | 0.05G/pod | - | 3 |
| Smart Gate | 1C | 2G | - | 1 |
| **总计** | **~4C** | **~8G** | **50GB** | - |

## 时间估算

- **阶段1**：2-3天
- **阶段2**：2-3天
- **阶段3**：1-2天
- **阶段4**：2-3天
- **总计**：7-11天

## 风险与应对

### 风险1：资源不足
- **应对**：先部署核心组件，逐步扩展

### 风险2：Bonree API配置错误
- **应对**：先在测试环境验证，再部署到生产

### 风险3：指标采集影响性能
- **应对**：合理设置采集间隔，监控采集器资源使用

## 下一步行动

1. 确认Bonree ONE平台API信息
2. 开始实施阶段1：部署Prometheus和基础Exporters
3. 验证基础监控功能
4. 逐步推进后续阶段

