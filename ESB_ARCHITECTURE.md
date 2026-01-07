# ESB访问计数服务架构说明

## 架构概述

实现了WebApp → ESB的微服务架构，WebApp通过调用ESB服务来获取和更新访问计数统计。

## 架构图

```
┌─────────────────────────────────────────────────────────────┐
│                    WebApp应用层                             │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐              ┌──────────────┐            │
│  │  WebApp Node 1│              │  WebApp Node 2│            │
│  │  (紫色主题)   │              │  (粉色主题)   │            │
│  │              │              │              │            │
│  │  index.html  │              │  index.html  │            │
│  │  + JavaScript│              │  + JavaScript│            │
│  │  (调用ESB)   │              │  (调用ESB)   │            │
│  └──────┬───────┘              └──────┬───────┘            │
│         │                             │                     │
│         │  HTTP请求                    │  HTTP请求            │
│         │  POST /api/counter          │  POST /api/counter  │
│         │  GET /api/stats             │  GET /api/stats     │
│         │                             │                     │
└─────────┼─────────────────────────────┼─────────────────────┘
          │                             │
          │                             │
          └─────────────┬───────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────┐
│                    ESB服务层                                 │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  ESB Node 1                                         │   │
│  │  (Node.js计数服务)                                   │   │
│  │                                                      │   │
│  │  counter-server.js                                  │   │
│  │  - POST /api/counter  (增加计数)                    │   │
│  │  - GET /api/counter   (获取计数)                    │   │
│  │  - GET /api/stats    (获取统计)                     │   │
│  │                                                      │   │
│  │  计数器存储: /tmp/esb-counter.txt                   │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                               │
│  Service: esb1-svc:9090                                      │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## 数据流

### 1. WebApp访问流程

```
用户访问WebApp
    ↓
WebApp页面加载 (index.html)
    ↓
JavaScript自动执行 callESB()
    ↓
发送 POST 请求到 esb1-svc:9090/api/counter
    ↓
ESB服务增加计数并返回新计数
    ↓
发送 GET 请求到 esb1-svc:9090/api/stats
    ↓
ESB服务返回统计信息
    ↓
WebApp页面显示: "第 X 次访问ESB服务"
```

### 2. ESB服务API

#### POST /api/counter
- **功能**: 增加访问计数
- **请求**: `POST http://esb1-svc:9090/api/counter`
- **响应**:
```json
{
  "success": true,
  "count": 5,
  "message": "访问计数已更新: 5"
}
```

#### GET /api/counter
- **功能**: 获取当前计数（不增加）
- **请求**: `GET http://esb1-svc:9090/api/counter`
- **响应**:
```json
{
  "success": true,
  "count": 5,
  "message": "当前访问计数: 5"
}
```

#### GET /api/stats
- **功能**: 获取统计信息
- **请求**: `GET http://esb1-svc:9090/api/stats`
- **响应**:
```json
{
  "success": true,
  "totalVisits": 5,
  "service": "ESB Node 1",
  "timestamp": "2025-12-28T03:50:00.000Z"
}
```

## 实现细节

### ESB服务 (Node.js)

- **镜像**: `node:18-alpine`
- **端口**: 9090
- **文件**: `counter-server.js`
- **存储**: `/tmp/esb-counter.txt` (临时文件，Pod重启会重置)

### WebApp集成

- **调用方式**: JavaScript Fetch API
- **服务地址**: `http://esb1-svc:9090` (通过Kubernetes Service DNS)
- **自动刷新**: 页面加载时自动调用，每30秒自动刷新

## 测试方法

### 1. 测试WebApp调用ESB

```bash
# 启动WebApp1
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080

# 浏览器访问: http://localhost:8081
# 应该看到ESB访问统计显示
```

### 2. 直接测试ESB API

```bash
# 启动ESB服务
kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090

# 测试API
curl -X POST http://localhost:9090/api/counter
curl http://localhost:9090/api/stats
```

### 3. 测试负载均衡 + ESB调用

```bash
# 通过负载均衡器访问
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 浏览器访问: http://localhost:8080
# 多次刷新，应该看到：
# - 不同的WebApp节点（紫色/粉色）
# - 每次刷新ESB计数都会增加
```

## 架构优势

1. **服务解耦**: WebApp和ESB独立部署，通过API通信
2. **可扩展性**: ESB可以独立扩展，不影响WebApp
3. **可观测性**: 通过计数统计可以观察服务调用情况
4. **微服务架构**: 符合微服务设计原则

## 注意事项

1. **计数器持久化**: 当前使用临时文件，Pod重启会重置计数
   - 生产环境建议使用数据库或Redis
2. **CORS配置**: ESB服务已配置CORS，允许跨域访问
3. **错误处理**: WebApp包含错误处理，ESB服务不可用时显示错误信息

