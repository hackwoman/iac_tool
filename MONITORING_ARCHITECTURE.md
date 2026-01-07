# 监控架构详细设计

## 架构图

```mermaid
graph TB
    subgraph "Bonree ONE 可观测平台"
        ONE[ONE Platform<br/>数据可视化/告警/分析]
    end
    
    subgraph "数据网关层"
        SG[Bonree Smart Gate<br/>Deployment<br/>1副本<br/>1C/2G]
        SGSvc[smartgate-service<br/>ClusterIP:8080]
    end
    
    subgraph "Kubernetes 集群 - ns-24maktta"
        subgraph "监控收集层"
            Prom[Prometheus Server<br/>Deployment<br/>1副本<br/>2C/4G<br/>50GB存储]
            PromSvc[prometheus-service<br/>ClusterIP:9090]
            PromPVC[prometheus-storage<br/>PVC:50Gi]
        end
        
        subgraph "指标采集层"
            NE[node-exporter<br/>DaemonSet<br/>1/node<br/>0.1C/0.1G]
            KSM[kube-state-metrics<br/>Deployment<br/>1副本<br/>0.5C/0.5G]
            CA[cadvisor<br/>DaemonSet<br/>1/node<br/>0.2C/0.3G]
        end
        
        subgraph "应用监控层"
            subgraph "WebApp1"
                WA1[webapp1 Pod]
                NX1[nginx-exporter<br/>Sidecar]
            end
            subgraph "WebApp2"
                WA2[webapp2 Pod]
                NX2[nginx-exporter<br/>Sidecar]
            end
            subgraph "ESB1"
                ESB[esb1 Pod]
                NPM[Node.js Metrics<br/>Endpoint]
            end
            subgraph "LoadBalancer"
                LB[nginx-lb Pod]
                NXLB[nginx-exporter<br/>Sidecar]
            end
        end
    end
    
    ONE <-->|HTTPS/API| SG
    SG <-->|remote_write| Prom
    Prom -->|抓取| NE
    Prom -->|抓取| KSM
    Prom -->|抓取| CA
    Prom -->|抓取| NX1
    Prom -->|抓取| NX2
    Prom -->|抓取| NXLB
    Prom -->|抓取| NPM
    
    NE -.->|采集| WA1
    NE -.->|采集| WA2
    NE -.->|采集| ESB
    NE -.->|采集| LB
    
    CA -.->|采集| WA1
    CA -.->|采集| WA2
    CA -.->|采集| ESB
    CA -.->|采集| LB
    
    KSM -.->|采集| WA1
    KSM -.->|采集| WA2
    KSM -.->|采集| ESB
    KSM -.->|采集| LB
```

## 数据流向

### 1. 指标采集流程

```
应用Pod/节点
    ↓
Exporters (node-exporter, cadvisor, kube-state-metrics)
    ↓
暴露指标端点 (HTTP /metrics)
    ↓
Prometheus Server (定期抓取)
    ↓
存储到本地TSDB
    ↓
remote_write → Bonree Smart Gate
    ↓
数据转换与上报
    ↓
Bonree ONE Platform
```

### 2. 服务发现流程

```
Kubernetes API Server
    ↓
Prometheus Service Discovery
    ↓
发现Pod/Service/Endpoint
    ↓
根据Annotation筛选
    ↓
配置抓取任务
    ↓
定期抓取指标
```

## 组件详细说明

### Prometheus Server

**功能**：
- 指标收集与存储
- 服务发现与自动配置
- 告警规则评估
- 数据查询API

**配置要点**：
- 抓取间隔：30秒
- 数据保留：15天
- 存储路径：/prometheus
- 使用PVC持久化

**资源需求**：
- CPU: 2核心
- 内存: 4GB
- 存储: 50GB

### node-exporter

**功能**：
- 收集节点级别的系统指标
- CPU、内存、磁盘、网络指标

**部署方式**：
- DaemonSet，每个节点一个实例
- 端口：9100

**资源需求**：
- CPU: 0.1核心/节点
- 内存: 0.1GB/节点

### kube-state-metrics

**功能**：
- 收集Kubernetes资源状态指标
- Pod、Service、Deployment等资源状态

**部署方式**：
- Deployment，单副本
- 端口：8080

**资源需求**：
- CPU: 0.5核心
- 内存: 0.5GB

### cadvisor

**功能**：
- 收集容器级别的资源使用指标
- CPU、内存、网络、文件系统指标

**部署方式**：
- DaemonSet，每个节点一个实例
- 通过kubelet API获取数据

**资源需求**：
- CPU: 0.2核心/节点
- 内存: 0.3GB/节点

### nginx-exporter

**功能**：
- 收集Nginx指标
- 请求数、响应时间、状态码、连接数

**部署方式**：
- Sidecar容器，与Nginx Pod共享网络
- 端口：9113

**资源需求**：
- CPU: 0.05核心/Pod
- 内存: 0.05GB/Pod

### Bonree Smart Gate

**功能**：
- 接收Prometheus remote_write数据
- 数据格式转换
- 上报到Bonree ONE平台

**部署方式**：
- Deployment，单副本
- 端口：8080

**资源需求**：
- CPU: 1核心
- 内存: 2GB

**配置参数**：
- Bonree ONE API地址
- API Key/Token
- 数据上报间隔

## 监控指标分类

### 基础设施指标
- 节点CPU、内存、磁盘、网络
- 容器资源使用
- Kubernetes资源状态

### 应用指标
- HTTP请求数、响应时间
- 错误率、状态码分布
- 连接数、并发数

### 业务指标
- ESB访问计数
- 负载均衡分发情况
- 服务健康状态

## 服务发现配置

### Pod级别监控

通过Pod Annotation控制：
```yaml
annotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "9113"
  prometheus.io/path: "/metrics"
```

### Service级别监控

通过Service Annotation控制：
```yaml
annotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "8080"
```

## 数据上报配置

### Prometheus remote_write

```yaml
remote_write:
  - url: "http://smartgate-service:8080/api/v1/write"
    queue_config:
      max_samples_per_send: 1000
      max_shards: 200
      capacity: 10000
    write_relabel_configs:
      - source_labels: [__name__]
        regex: '.*'
        action: keep
```

### Smart Gate配置

```yaml
bonree:
  api_url: "https://api.bonree.com/v1/metrics"
  api_key: "YOUR_API_KEY"
  batch_size: 1000
  flush_interval: 30s
```

## 高可用设计

### Prometheus高可用（可选）

- 使用Prometheus Federation
- 或使用Thanos进行长期存储和查询

### Smart Gate高可用

- 可以部署多个副本
- 使用Service进行负载均衡
- 支持数据去重

## 安全考虑

1. **网络隔离**
   - 监控组件使用独立的Service
   - 限制访问权限

2. **认证授权**
   - Smart Gate使用API Key认证
   - Prometheus可以配置Basic Auth

3. **数据加密**
   - 与Bonree ONE平台通信使用HTTPS
   - 敏感信息使用Secret存储

## 性能优化

1. **采集优化**
   - 合理设置采集间隔
   - 使用Recording Rules预计算
   - 过滤不必要的指标

2. **存储优化**
   - 配置数据压缩
   - 使用时间序列数据库优化
   - 定期清理旧数据

3. **查询优化**
   - 使用索引加速查询
   - 避免全量扫描
   - 使用聚合函数

