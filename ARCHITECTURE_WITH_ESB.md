# 完整架构图 - 包含ESB服务

## 系统架构总览

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          完整系统架构                                         │
│                    Kubernetes集群: ns-24maktta                              │
└─────────────────────────────────────────────────────────────────────────────┘

外部用户/客户端
      │
      │ HTTP/HTTPS
      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                          Ingress Controller Layer                           │
│                         (Nginx Ingress Controller)                          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                               │
│  ┌────────────────────────────┐      ┌────────────────────────────┐       │
│  │ webapp-lb-ingress          │      │ esb1-ingress               │       │
│  │ Host: webapp.example.com   │      │ Host: esb1.example.com     │       │
│  └────────────┬───────────────┘      └────────────┬───────────────┘       │
│               │                                   │                         │
└───────────────┼───────────────────────────────────┼─────────────────────────┘
                │                                   │
                ▼                                   ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                        Load Balancer Layer                                   │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                               │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │ nginx-lb (Deployment)                                                │   │
│  │ - 负载均衡: webapp1-svc, webapp2-svc                                 │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
│                              │                                               │
│                              ▼                                               │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │ nginx-lb-service (Service:80)                                        │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└───────────────────────────────┬───────────────────────────────────────────────┘
                                │
                                │ Load Balancing
                                │
                ┌───────────────┴───────────────┐
                │                               │
                ▼                               ▼
┌───────────────────────────────┐  ┌───────────────────────────────┐
│   WebApp Application Layer     │  │   WebApp Application Layer    │
│         (Node 1)             │  │         (Node 2)               │
├───────────────────────────────┤  ├───────────────────────────────┤
│                               │  │                               │
│  webapp1 (Deployment)        │  │  webapp2 (Deployment)          │
│  ├─ nginx:latest             │  │  ├─ nginx:latest             │
│  ├─ 自定义HTML (紫色主题)      │  │  ├─ 自定义HTML (粉色主题)      │
│  ├─ JavaScript               │  │  ├─ JavaScript               │
│  └─ 调用ESB服务              │  │  └─ 调用ESB服务              │
│                               │  │                               │
│  webapp1-svc (Service:8080)  │  │  webapp2-svc (Service:8080)  │
│                               │  │                               │
└───────────────┬───────────────┘  └───────────────┬───────────────┘
                │                                   │
                │  HTTP请求                          │  HTTP请求
                │  POST /api/counter                │  POST /api/counter
                │  GET /api/stats                   │  GET /api/stats
                │                                   │
                └───────────────┬───────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                      ESB Service Layer                                       │
│                           (Node 1)                                          │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                               │
│  esb1 (Deployment)                                                           │
│  ├─ node:18-alpine                                                          │
│  ├─ counter-server.js (Node.js服务)                                         │
│  ├─ API端点:                                                                │
│  │   - POST /api/counter (增加计数)                                         │
│  │   - GET /api/counter (获取计数)                                          │
│  │   - GET /api/stats (获取统计)                                            │
│  └─ 计数器存储: /tmp/esb-counter.txt                                        │
│                                                                               │
│  esb1-svc (Service:9090)                                                     │
│                                                                               │
└─────────────────────────────────────────────────────────────────────────────┘
```

## 数据流向

### 完整请求流程

```
用户请求
  ↓
Ingress Controller
  ↓
nginx-lb-service (负载均衡器)
  ↓
    ├─→ webapp1-svc → webapp1 Pod
    │   └─→ index.html (JavaScript)
    │       └─→ fetch('http://esb1-svc:9090/api/counter')
    │           └─→ esb1-svc → esb1 Pod (Node.js)
    │               └─→ 返回计数统计
    │
    └─→ webapp2-svc → webapp2 Pod
        └─→ index.html (JavaScript)
            └─→ fetch('http://esb1-svc:9090/api/counter')
                └─→ esb1-svc → esb1 Pod (Node.js)
                    └─→ 返回计数统计
```

## 资源清单（更新）

### Deployment资源

| 资源名称 | 镜像 | 端口 | 功能 |
|---------|------|------|------|
| webapp1 | nginx:latest | 8080 | WebApp节点1，调用ESB |
| webapp2 | nginx:latest | 8080 | WebApp节点2，调用ESB |
| esb1 | node:18-alpine | 9090 | ESB计数服务 |
| nginx-lb | nginx:latest | 80 | 负载均衡器 |

### Service资源

| 资源名称 | 类型 | 端口 | 后端 |
|---------|------|------|------|
| webapp1-svc | ClusterIP | 8080 | webapp1 |
| webapp2-svc | ClusterIP | 8080 | webapp2 |
| esb1-svc | ClusterIP | 9090 | esb1 |
| nginx-lb-service | ClusterIP | 80 | nginx-lb |

### ConfigMap资源

| 资源名称 | 内容 | 挂载到 |
|---------|------|--------|
| webapp1-html | index.html (含ESB调用) | webapp1:/usr/share/nginx/html |
| webapp2-html | index.html (含ESB调用) | webapp2:/usr/share/nginx/html |
| esb1-counter | counter-server.js, index.html | esb1:/app |

## API接口说明

### ESB服务API

| 端点 | 方法 | 功能 | 响应示例 |
|------|------|------|---------|
| /api/counter | POST | 增加计数 | `{"success":true,"count":5}` |
| /api/counter | GET | 获取计数 | `{"success":true,"count":5}` |
| /api/stats | GET | 获取统计 | `{"success":true,"totalVisits":5}` |

## 测试场景

### 场景1: 直接访问WebApp

```bash
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
# 浏览器: http://localhost:8081
# 应该看到: "第 X 次访问ESB服务"
```

### 场景2: 通过负载均衡器访问

```bash
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
# 浏览器: http://localhost:8080
# 多次刷新:
# - 看到不同的WebApp节点（紫色/粉色）
# - 每次刷新ESB计数都会增加
```

### 场景3: 直接访问ESB API

```bash
kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090
curl -X POST http://localhost:9090/api/counter
curl http://localhost:9090/api/stats
```

## 架构特点

1. **微服务架构**: WebApp和ESB独立部署
2. **服务发现**: 通过Kubernetes Service DNS自动发现
3. **负载均衡**: WebApp层有负载均衡，ESB层独立服务
4. **可观测性**: ESB提供访问计数统计
5. **前后端分离**: WebApp前端通过API调用后端服务

