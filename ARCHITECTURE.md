# 资源架构图和资源清单

## 架构图

### Mermaid 架构图

```mermaid
graph TB
    subgraph "外部访问"
        Internet[Internet/用户]
    end
    
    subgraph "Kubernetes集群 - ns-24maktta"
        subgraph "Ingress层"
            Ingress1[webapp-lb-ingress<br/>webapp.example.com]
            Ingress2[esb1-ingress<br/>esb1.example.com]
        end
        
        subgraph "负载均衡层"
            NginxLB[nginx-lb<br/>Deployment<br/>1副本]
            NginxSvc[nginx-lb-service<br/>ClusterIP:80]
            NginxCM[nginx-lb-nginx-config<br/>ConfigMap]
        end
        
        subgraph "WebApp应用层"
            subgraph "WebApp节点1"
                WebApp1[webapp1<br/>Deployment<br/>1副本<br/>2C/4G]
                WebApp1Svc[webapp1-svc<br/>ClusterIP:8080]
                WebApp1PVC[webapp1-storage<br/>PVC:10Gi]
            end
            
            subgraph "WebApp节点2"
                WebApp2[webapp2<br/>Deployment<br/>1副本<br/>2C/4G]
                WebApp2Svc[webapp2-svc<br/>ClusterIP:8080]
                WebApp2PVC[webapp2-storage<br/>PVC:10Gi]
            end
        end
        
        subgraph "ESB应用层"
            ESB1[esb1<br/>Deployment<br/>1副本<br/>2C/4G]
            ESB1Svc[esb1-svc<br/>ClusterIP:9090]
            ESB1PVC[esb1-storage<br/>PVC:10Gi]
        end
    end
    
    Internet -->|HTTPS/HTTP| Ingress1
    Internet -->|HTTPS/HTTP| Ingress2
    
    Ingress1 -->|路由到| NginxSvc
    Ingress2 -->|路由到| ESB1Svc
    
    NginxSvc -->|负载均衡| NginxLB
    NginxLB -->|读取配置| NginxCM
    NginxLB -->|转发请求| WebApp1Svc
    NginxLB -->|转发请求| WebApp2Svc
    
    WebApp1Svc -->|选择Pod| WebApp1
    WebApp2Svc -->|选择Pod| WebApp2
    ESB1Svc -->|选择Pod| ESB1
    
    WebApp1 -->|挂载| WebApp1PVC
    WebApp2 -->|挂载| WebApp2PVC
    ESB1 -->|挂载| ESB1PVC
    
    style Internet fill:#e1f5ff
    style Ingress1 fill:#fff4e1
    style Ingress2 fill:#fff4e1
    style NginxLB fill:#ffe1f5
    style NginxSvc fill:#ffe1f5
    style WebApp1 fill:#e1ffe1
    style WebApp2 fill:#e1ffe1
    style ESB1 fill:#f5e1ff
```

### ASCII 架构图

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        外部访问层 (Internet)                             │
└────────────────────────────┬────────────────────────────────────────────┘
                             │
                             │ HTTPS/HTTP
                             │
        ┌────────────────────┴────────────────────┐
        │                                          │
        ▼                                          ▼
┌──────────────────┐                    ┌──────────────────┐
│  Ingress Controller                    │  Ingress Controller
│  (Nginx Ingress)                       │  (Nginx Ingress)
├──────────────────┤                    ├──────────────────┤
│ webapp-lb-ingress│                    │  esb1-ingress    │
│ webapp.example.com│                    │ esb1.example.com │
└────────┬─────────┘                    └────────┬─────────┘
         │                                        │
         │                                        │
         ▼                                        ▼
┌─────────────────────────────────────────────────────────────┐
│              负载均衡层 (Load Balancer Layer)                 │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  nginx-lb (Deployment)                              │   │
│  │  - 副本数: 1                                         │   │
│  │  - CPU: 100m-500m                                   │   │
│  │  - 内存: 128Mi-256Mi                                 │   │
│  │  - 端口: 80                                          │   │
│  └─────────────────────────────────────────────────────┘   │
│                        │                                     │
│                        │ 读取配置                             │
│                        ▼                                     │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  nginx-lb-nginx-config (ConfigMap)                  │   │
│  │  - Upstream: webapp1-svc, webapp2-svc               │   │
│  │  - 算法: least_conn                                 │   │
│  └─────────────────────────────────────────────────────┘   │
│                        │                                     │
│                        ▼                                     │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  nginx-lb-service (Service)                         │   │
│  │  - 类型: ClusterIP                                  │   │
│  │  - 端口: 80                                         │   │
│  └─────────────────────────────────────────────────────┘   │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ 负载均衡分发
                         │
        ┌────────────────┴────────────────┐
        │                                 │
        ▼                                 ▼
┌──────────────────────┐      ┌──────────────────────┐
│   WebApp应用层        │      │   WebApp应用层        │
│   (节点1)            │      │   (节点2)            │
├──────────────────────┤      ├──────────────────────┤
│                      │      │                      │
│ webapp1 (Deployment) │      │ webapp2 (Deployment) │
│ - 副本数: 1          │      │ - 副本数: 1          │
│ - CPU: 2核 (2000m)   │      │ - CPU: 2核 (2000m)   │
│ - 内存: 4GB (4Gi)     │      │ - 内存: 4GB (4Gi)    │
│ - 端口: 8080         │      │ - 端口: 8080         │
│                      │      │                      │
│ webapp1-svc          │      │ webapp2-svc          │
│ (Service:8080)       │      │ (Service:8080)       │
│                      │      │                      │
│ webapp1-storage      │      │ webapp2-storage      │
│ (PVC: 10Gi)          │      │ (PVC: 10Gi)          │
└──────────────────────┘      └──────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    ESB应用层 (节点1)                         │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  esb1 (Deployment)                                           │
│  - 副本数: 1                                                 │
│  - CPU: 2核 (2000m)                                          │
│  - 内存: 4GB (4Gi)                                           │
│  - 端口: 9090                                                │
│                                                               │
│  esb1-svc (Service:9090)                                     │
│                                                               │
│  esb1-storage (PVC: 10Gi)                                     │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## 资源清单表格

### 1. Deployment 资源

| 资源名称 | 命名空间 | 副本数 | CPU请求/限制 | 内存请求/限制 | 容器端口 | 镜像 | 用途 |
|---------|---------|--------|-------------|-------------|---------|------|------|
| webapp1 | ns-24maktta | 1 | 2000m/2000m | 4Gi/4Gi | 8080 | nginx:latest | WebApp节点1 |
| webapp2 | ns-24maktta | 1 | 2000m/2000m | 4Gi/4Gi | 8080 | nginx:latest | WebApp节点2 |
| esb1 | ns-24maktta | 1 | 2000m/2000m | 4Gi/4Gi | 9090 | nginx:latest | ESB节点1 |
| nginx-lb | ns-24maktta | 1 | 100m/500m | 128Mi/256Mi | 80 | nginx:latest | Nginx负载均衡器 |

### 2. Service 资源

| 资源名称 | 命名空间 | 类型 | 端口 | 目标端口 | 后端Pod | 用途 |
|---------|---------|------|------|---------|---------|------|
| webapp1-svc | ns-24maktta | ClusterIP | 8080 | 8080 | webapp1 | WebApp节点1服务 |
| webapp2-svc | ns-24maktta | ClusterIP | 8080 | 8080 | webapp2 | WebApp节点2服务 |
| esb1-svc | ns-24maktta | ClusterIP | 9090 | 9090 | esb1 | ESB节点1服务 |
| nginx-lb-service | ns-24maktta | ClusterIP | 80 | 80 | nginx-lb | Nginx负载均衡器服务 |

### 3. PersistentVolumeClaim (PVC) 资源

| 资源名称 | 命名空间 | 大小 | 存储类 | 访问模式 | 挂载到 | 用途 |
|---------|---------|------|--------|---------|--------|------|
| webapp1-storage | ns-24maktta | 10Gi | sealos-storage | ReadWriteOnce | webapp1:/app/data | WebApp节点1存储 |
| webapp2-storage | ns-24maktta | 10Gi | sealos-storage | ReadWriteOnce | webapp2:/app/data | WebApp节点2存储 |
| esb1-storage | ns-24maktta | 10Gi | sealos-storage | ReadWriteOnce | esb1:/app/data | ESB节点1存储 |

### 4. Ingress 资源

| 资源名称 | 命名空间 | Host | 路径 | 后端服务 | 端口 | TLS | 用途 |
|---------|---------|------|------|---------|------|-----|------|
| webapp-lb-ingress | ns-24maktta | webapp.example.com | / | nginx-lb-service | 80 | 否 | WebApp负载均衡入口 |
| esb1-ingress | ns-24maktta | esb1.example.com | / | esb1-svc | 9090 | 否 | ESB独立入口 |

### 5. ConfigMap 资源

| 资源名称 | 命名空间 | 配置内容 | 挂载到 | 用途 |
|---------|---------|---------|--------|------|
| nginx-lb-nginx-config | ns-24maktta | Nginx upstream配置 | nginx-lb:/etc/nginx/conf.d | Nginx负载均衡配置 |

### 6. 资源汇总统计

| 资源类型 | 数量 | 总CPU请求 | 总CPU限制 | 总内存请求 | 总内存限制 | 总存储 |
|---------|------|----------|----------|-----------|-----------|--------|
| Deployment | 4 | 6100m (6.1核) | 6500m (6.5核) | 8.125Gi | 8.25Gi | - |
| Service | 4 | - | - | - | - | - |
| PVC | 3 | - | - | - | - | 30Gi |
| Ingress | 2 | - | - | - | - | - |
| ConfigMap | 1 | - | - | - | - | - |
| **总计** | **14** | **6.1核** | **6.5核** | **8.125GB** | **8.25GB** | **30GB** |

## 网络流量路径

### WebApp访问路径

```
用户请求
  ↓
webapp.example.com (DNS解析)
  ↓
Ingress Controller (Nginx Ingress)
  ↓
webapp-lb-ingress (Ingress规则)
  ↓
nginx-lb-service (Service:80)
  ↓
nginx-lb (Pod) - 负载均衡算法: least_conn
  ↓
    ├─→ webapp1-svc:8080 → webapp1 Pod
    └─→ webapp2-svc:8080 → webapp2 Pod
```

### ESB访问路径

```
用户请求
  ↓
esb1.example.com (DNS解析)
  ↓
Ingress Controller (Nginx Ingress)
  ↓
esb1-ingress (Ingress规则)
  ↓
esb1-svc:9090 (Service)
  ↓
esb1 Pod
```

## 服务发现和DNS

### 内部DNS地址

| 服务名称 | DNS地址 | 端口 |
|---------|---------|------|
| webapp1-svc | webapp1-svc.ns-24maktta.svc.cluster.local | 8080 |
| webapp2-svc | webapp2-svc.ns-24maktta.svc.cluster.local | 8080 |
| esb1-svc | esb1-svc.ns-24maktta.svc.cluster.local | 9090 |
| nginx-lb-service | nginx-lb-service.ns-24maktta.svc.cluster.local | 80 |

### 简化访问方式

在同一个命名空间内，可以直接使用服务名称：

```bash
# 访问webapp1
curl http://webapp1-svc:8080

# 访问webapp2
curl http://webapp2-svc:8080

# 访问esb1
curl http://esb1-svc:9090

# 访问nginx负载均衡器
curl http://nginx-lb-service:80
```

## 环境变量配置

### WebApp节点环境变量

| 节点 | NODE_ID | APP_TYPE | SERVICE_PORT |
|------|---------|----------|--------------|
| webapp1 | 1 | webapp | 8080 |
| webapp2 | 2 | webapp | 8080 |

### ESB节点环境变量

| 节点 | NODE_ID | APP_TYPE | SERVICE_PORT |
|------|---------|----------|--------------|
| esb1 | 1 | esb | 9090 |

## 存储挂载点

| Pod | PVC名称 | 挂载路径 | 访问模式 |
|-----|---------|---------|---------|
| webapp1 | webapp1-storage | /app/data | ReadWriteOnce |
| webapp2 | webapp2-storage | /app/data | ReadWriteOnce |
| esb1 | esb1-storage | /app/data | ReadWriteOnce |

## 负载均衡配置详情

### Nginx Upstream配置

```nginx
upstream backend {
    least_conn;  # 最少连接算法
    server webapp1-svc.ns-24maktta.svc.cluster.local:8080 weight=1;
    server webapp2-svc.ns-24maktta.svc.cluster.local:8080 weight=1;
}
```

### 负载均衡特性

- **算法**: least_conn (最少连接)
- **权重**: 两个后端权重相等 (weight=1)
- **健康检查**: 支持代理超时配置
- **超时设置**:
  - proxy_connect_timeout: 5s
  - proxy_send_timeout: 10s
  - proxy_read_timeout: 10s

## 高可用性设计

### 当前配置

- **WebApp层**: 2个节点，通过负载均衡实现高可用
- **ESB层**: 1个节点（可扩展）
- **负载均衡器**: 1个副本（可扩展）

### 扩展建议

1. **增加WebApp副本数**: 将webapp1和webapp2的replicas增加到2或更多
2. **增加ESB节点**: 添加esb2、esb3等节点
3. **负载均衡器高可用**: 将nginx-lb的replicas增加到2或更多
4. **存储**: 考虑使用ReadWriteMany存储类以支持多Pod共享

## 监控和健康检查

### 健康检查端点

| 服务 | 健康检查端点 | 说明 |
|------|------------|------|
| nginx-lb | /health | 返回200状态码 |

### 建议的监控指标

- Pod CPU和内存使用率
- Service请求量和延迟
- PVC存储使用率
- Ingress请求量和错误率
- 负载均衡器后端健康状态

