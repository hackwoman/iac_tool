# 资源清单表

## 快速参考

### 资源概览

| 资源类型 | 数量 | 说明 |
|---------|------|------|
| Deployment | 4 | 应用部署（3个应用 + 1个负载均衡器） |
| Service | 4 | 服务暴露 |
| PVC | 3 | 持久化存储卷 |
| Ingress | 2 | 外部访问入口 |
| ConfigMap | 1 | 配置管理 |
| **总计** | **14** | **所有Kubernetes资源** |

---

## 详细资源表格

### 1. Deployment 部署资源

| # | 名称 | 命名空间 | 副本 | CPU | 内存 | 端口 | 镜像 | 存储挂载 | 标签 |
|---|------|---------|------|-----|------|------|------|---------|------|
| 1 | webapp1 | ns-24maktta | 1 | 2核 | 4GB | 8080 | nginx:latest | webapp1-storage | app=webapp1 |
| 2 | webapp2 | ns-24maktta | 1 | 2核 | 4GB | 8080 | nginx:latest | webapp2-storage | app=webapp2 |
| 3 | esb1 | ns-24maktta | 1 | 2核 | 4GB | 9090 | nginx:latest | esb1-storage | app=esb1 |
| 4 | nginx-lb | ns-24maktta | 1 | 0.1-0.5核 | 128-256MB | 80 | nginx:latest | - | app=nginx-lb |

**资源总计**: CPU请求 6.1核 / CPU限制 6.5核 | 内存请求 8.125GB / 内存限制 8.25GB

---

### 2. Service 服务资源

| # | 名称 | 命名空间 | 类型 | 端口 | 目标端口 | Selector | 后端Pod |
|---|------|---------|------|------|----------|----------|---------|
| 1 | webapp1-svc | ns-24maktta | ClusterIP | 8080 | 8080 | app=webapp1 | webapp1 |
| 2 | webapp2-svc | ns-24maktta | ClusterIP | 8080 | 8080 | app=webapp2 | webapp2 |
| 3 | esb1-svc | ns-24maktta | ClusterIP | 9090 | 9090 | app=esb1 | esb1 |
| 4 | nginx-lb-service | ns-24maktta | ClusterIP | 80 | 80 | app=nginx-lb | nginx-lb |

**DNS地址格式**: `<service-name>.ns-24maktta.svc.cluster.local`

---

### 3. PersistentVolumeClaim 存储卷

| # | 名称 | 命名空间 | 大小 | 存储类 | 访问模式 | 挂载Pod | 挂载路径 |
|---|------|---------|------|--------|---------|---------|---------|
| 1 | webapp1-storage | ns-24maktta | 10Gi | sealos-storage | ReadWriteOnce | webapp1 | /app/data |
| 2 | webapp2-storage | ns-24maktta | 10Gi | sealos-storage | ReadWriteOnce | webapp2 | /app/data |
| 3 | esb1-storage | ns-24maktta | 10Gi | sealos-storage | ReadWriteOnce | esb1 | /app/data |

**存储总计**: 30Gi

---

### 4. Ingress 入口资源

| # | 名称 | 命名空间 | Host | 路径 | 后端服务 | 端口 | TLS | 类 |
|---|------|---------|------|------|---------|------|-----|-----|
| 1 | webapp-lb-ingress | ns-24maktta | webapp.example.com | / | nginx-lb-service | 80 | 否 | nginx |
| 2 | esb1-ingress | ns-24maktta | esb1.example.com | / | esb1-svc | 9090 | 否 | nginx |

**访问URL**:
- WebApp: `http://webapp.example.com/`
- ESB: `http://esb1.example.com/`

---

### 5. ConfigMap 配置资源

| # | 名称 | 命名空间 | 配置项 | 挂载到 | 挂载路径 |
|---|------|---------|--------|--------|---------|
| 1 | nginx-lb-nginx-config | ns-24maktta | nginx.conf | nginx-lb | /etc/nginx/conf.d |

**配置内容**: Nginx upstream配置，包含webapp1和webapp2的后端服务

---

## 资源关系映射表

### Pod → Service → Ingress 映射

| Pod名称 | Service名称 | Ingress名称 | 外部访问地址 |
|---------|------------|------------|------------|
| webapp1 | webapp1-svc | webapp-lb-ingress | webapp.example.com |
| webapp2 | webapp2-svc | webapp-lb-ingress | webapp.example.com |
| esb1 | esb1-svc | esb1-ingress | esb1.example.com |
| nginx-lb | nginx-lb-service | webapp-lb-ingress | webapp.example.com |

### Pod → PVC 映射

| Pod名称 | PVC名称 | 大小 | 挂载路径 |
|---------|---------|------|---------|
| webapp1 | webapp1-storage | 10Gi | /app/data |
| webapp2 | webapp2-storage | 10Gi | /app/data |
| esb1 | esb1-storage | 10Gi | /app/data |

### 负载均衡器 → 后端服务映射

| 负载均衡器 | 后端服务1 | 后端服务2 | 算法 |
|-----------|----------|----------|------|
| nginx-lb | webapp1-svc:8080 | webapp2-svc:8080 | least_conn |

---

## 端口分配表

| 服务/应用 | 容器端口 | Service端口 | 协议 | 说明 |
|----------|---------|------------|------|------|
| webapp1 | 8080 | 8080 | TCP | WebApp节点1 |
| webapp2 | 8080 | 8080 | TCP | WebApp节点2 |
| esb1 | 9090 | 9090 | TCP | ESB节点1 |
| nginx-lb | 80 | 80 | TCP | 负载均衡器 |

---

## 环境变量配置表

### WebApp节点

| 变量名 | webapp1值 | webapp2值 |
|--------|----------|----------|
| NODE_ID | 1 | 2 |
| APP_TYPE | webapp | webapp |
| SERVICE_PORT | 8080 | 8080 |

### ESB节点

| 变量名 | esb1值 |
|--------|-------|
| NODE_ID | 1 |
| APP_TYPE | esb |
| SERVICE_PORT | 9090 |

---

## 资源标签表

### 通用标签

所有资源都包含以下标签：
- `managed = "terraform"` - 标识由Terraform管理

### 应用特定标签

| 资源 | app标签 | 说明 |
|------|---------|------|
| webapp1相关资源 | app=webapp1 | WebApp节点1 |
| webapp2相关资源 | app=webapp2 | WebApp节点2 |
| esb1相关资源 | app=esb1 | ESB节点1 |
| nginx-lb相关资源 | app=nginx-lb | 负载均衡器 |

---

## 命名规则表

### 命名格式

| 资源类型 | 命名格式 | 示例 |
|---------|---------|------|
| Deployment | `<应用类型><节点编号>` | webapp1, webapp2, esb1 |
| Service | `<应用类型><节点编号>-svc` | webapp1-svc, esb1-svc |
| PVC | `<应用类型><节点编号>-storage` | webapp1-storage, esb1-storage |
| Ingress | `<应用类型>-<用途>-ingress` | webapp-lb-ingress, esb1-ingress |
| ConfigMap | `<负载均衡器名称>-nginx-config` | nginx-lb-nginx-config |

### 节点编号规则

- WebApp节点: 从1开始递增 (webapp1, webapp2, ...)
- ESB节点: 从1开始递增 (esb1, esb2, ...)
- 负载均衡器: 使用固定名称 (nginx-lb)

---

## 资源查询命令

### 查看所有资源

```bash
# 查看所有Deployment
kubectl get deployments -n ns-24maktta

# 查看所有Service
kubectl get services -n ns-24maktta

# 查看所有PVC
kubectl get pvc -n ns-24maktta

# 查看所有Ingress
kubectl get ingress -n ns-24maktta

# 查看所有ConfigMap
kubectl get configmap -n ns-24maktta

# 查看所有Pod
kubectl get pods -n ns-24maktta
```

### 查看资源详情

```bash
# 查看Deployment详情
kubectl describe deployment <name> -n ns-24maktta

# 查看Service详情
kubectl describe service <name> -n ns-24maktta

# 查看Pod日志
kubectl logs <pod-name> -n ns-24maktta
```

---

## 资源统计汇总

### 计算资源

| 资源类型 | 请求总量 | 限制总量 |
|---------|---------|---------|
| CPU | 6.1核 (6100m) | 6.5核 (6500m) |
| 内存 | 8.125GB (8.125Gi) | 8.25GB (8.25Gi) |

### 存储资源

| 资源类型 | 总量 |
|---------|------|
| PVC | 30Gi (3个 × 10Gi) |

### 网络资源

| 资源类型 | 数量 |
|---------|------|
| Service | 4 |
| Ingress | 2 |
| 端口 | 4个不同端口 (80, 8080, 9090) |

---

## 快速访问地址

### 内部访问（集群内）

```bash
# WebApp节点1
curl http://webapp1-svc:8080

# WebApp节点2
curl http://webapp2-svc:8080

# ESB节点
curl http://esb1-svc:9090

# Nginx负载均衡器
curl http://nginx-lb-service:80
```

### 外部访问（通过Ingress）

```bash
# WebApp（通过负载均衡）
curl http://webapp.example.com

# ESB
curl http://esb1.example.com
```

---

## 资源依赖关系

```
Ingress
  └─→ Service
        └─→ Deployment
              ├─→ Pod
              └─→ PVC (存储)
              
ConfigMap
  └─→ Deployment (nginx-lb)
        └─→ Pod
```

---

## 更新日期

最后更新: 2024年（根据实际部署时间更新）

