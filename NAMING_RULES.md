# 资源命名规则文档

## 概述

本文档定义了资源节点的命名规则，使用数字来区分不同资源节点，确保资源名称的唯一性和可识别性。

## 命名规则

### 规则说明

资源命名采用以下格式：
```
<应用类型><节点编号>@<命名空间>
```

其中：
- `<应用类型>`: 应用类型标识（如：webapp、esb等）
- `<节点编号>`: 数字编号，从1开始递增，用于区分同一类型的多个节点
- `<命名空间>`: Kubernetes命名空间

### 命名示例

#### WebApp节点
- `webapp1@default` - 第一个WebApp节点，位于default命名空间
- `webapp2@default` - 第二个WebApp节点，位于default命名空间
- `webapp3@production` - 第三个WebApp节点，位于production命名空间

#### ESB节点
- `esb1@default` - 第一个ESB节点，位于default命名空间
- `esb2@default` - 第二个ESB节点，位于default命名空间

### 资源命名映射

在Kubernetes资源中，命名规则映射如下：

| 资源类型 | 命名格式 | 示例 |
|---------|---------|------|
| Deployment | `<应用类型><节点编号>` | `webapp1`, `webapp2`, `esb1` |
| Service | `<应用类型><节点编号>-svc` | `webapp1-svc`, `webapp2-svc`, `esb1-svc` |
| PVC | `<应用类型><节点编号>-storage` | `webapp1-storage`, `webapp2-storage`, `esb1-storage` |
| Ingress | `<应用类型><节点编号>-ingress` | `esb1-ingress` |
| ConfigMap | `<应用类型><节点编号>-config` | `webapp1-config` |

### 当前资源方案命名

根据当前资源方案配置：

#### WebApp节点
- **webapp1**: 
  - Deployment: `webapp1`
  - Service: `webapp1-svc`
  - PVC: `webapp1-storage`
  - 端口: `8080`
  - 节点编号: `1`

- **webapp2**: 
  - Deployment: `webapp2`
  - Service: `webapp2-svc`
  - PVC: `webapp2-storage`
  - 端口: `8080`
  - 节点编号: `2`

#### ESB节点
- **esb1**: 
  - Deployment: `esb1`
  - Service: `esb1-svc`
  - PVC: `esb1-storage`
  - 端口: `9090`
  - 节点编号: `1`

#### 负载均衡器
- **nginx-lb**: 
  - Deployment: `nginx-lb`
  - Service: `nginx-lb-service`
  - ConfigMap: `nginx-lb-nginx-config`
  - 端口: `80`

## 端口分配规则

### 端口分配策略

为了避免端口冲突，采用以下端口分配规则：

1. **WebApp节点**: 使用 `8080` 端口（可扩展为 8080, 8081, 8082...）
2. **ESB节点**: 使用 `9090` 端口（可扩展为 9090, 9091, 9092...）
3. **负载均衡器**: 使用 `80` 端口
4. **Ingress**: 使用标准HTTP(80)和HTTPS(443)端口

### 当前端口分配

| 资源 | 容器端口 | Service端口 | 说明 |
|------|---------|------------|------|
| webapp1 | 8080 | 8080 | WebApp节点1 |
| webapp2 | 8080 | 8080 | WebApp节点2 |
| esb1 | 9090 | 9090 | ESB节点1 |
| nginx-lb | 80 | 80 | Nginx负载均衡器 |

## 地址分配规则

### Service地址分配

Kubernetes Service会自动分配ClusterIP，地址分配规则如下：

1. **ClusterIP范围**: 由Kubernetes集群配置决定（通常是 `10.96.0.0/12`）
2. **Service DNS**: 格式为 `<service-name>.<namespace>.svc.cluster.local`
3. **内部访问**: 使用Service名称即可（如 `webapp1-svc`）

### 当前Service地址映射

| Service名称 | DNS地址 | 说明 |
|------------|--------|------|
| webapp1-svc | `webapp1-svc.default.svc.cluster.local` | WebApp节点1服务 |
| webapp2-svc | `webapp2-svc.default.svc.cluster.local` | WebApp节点2服务 |
| esb1-svc | `esb1-svc.default.svc.cluster.local` | ESB节点1服务 |
| nginx-lb-service | `nginx-lb-service.default.svc.cluster.local` | Nginx负载均衡器服务 |

### Ingress地址分配

| Ingress名称 | Host | 路径 | 后端服务 | 说明 |
|------------|------|------|---------|------|
| webapp-lb-ingress | `webapp.example.com` | `/` | `nginx-lb-service:80` | WebApp负载均衡入口 |
| esb1-ingress | `esb1.example.com` | `/` | `esb1-svc:9090` | ESB独立入口 |

## 扩展规则

### 添加新节点

当需要添加新节点时，遵循以下规则：

1. **确定应用类型**: 选择应用类型（webapp、esb等）
2. **分配节点编号**: 使用下一个可用编号（如已有webapp1、webapp2，新节点为webapp3）
3. **分配端口**: 
   - WebApp: 8080 + (节点编号 - 1) * 10（如webapp3使用8090）
   - ESB: 9090 + (节点编号 - 1) * 10（如esb2使用9100）
4. **创建资源**: 按照命名规则创建Deployment、Service、PVC等资源

### 示例：添加webapp3

```hcl
{
  name           = "webapp3"
  ports = [
    {
      container_port = 8090  # 8080 + (3-1)*10
      protocol       = "TCP"
      name           = "http"
    }
  ]
  volume_mounts = [
    {
      name       = "webapp3-storage"
      mount_path = "/app/data"
    }
  ]
}
```

## 最佳实践

1. **保持一致性**: 所有资源命名遵循相同的规则
2. **编号连续性**: 节点编号应连续，避免跳号
3. **文档更新**: 添加新节点时及时更新本文档
4. **命名空间隔离**: 不同环境使用不同命名空间（dev、staging、prod）
5. **资源标签**: 使用标签标识资源类型和节点编号

## 资源标签规范

建议为所有资源添加以下标签：

```yaml
labels:
  app: <应用类型><节点编号>
  app-type: <应用类型>
  node-id: <节点编号>
  namespace: <命名空间>
  managed: terraform
```

示例：
```yaml
labels:
  app: webapp1
  app-type: webapp
  node-id: "1"
  namespace: default
  managed: terraform
```


