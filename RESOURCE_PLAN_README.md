# 新资源方案使用说明

## 概述

本资源方案创建了3个Pod，配置了nginx负载均衡，实现了高可用的Web应用架构。

## 资源配置

### Pod配置

- **数量**: 3个Pod
- **资源配置**: 
  - CPU: 2核 (2000m)
  - 内存: 4GB (4Gi)
  - 存储: 10GB (10Gi)

### 节点分配

1. **WebApp节点1 (webapp1)**
   - 端口: 8080
   - 存储: webapp1-storage (10Gi)
   - 节点编号: 1

2. **WebApp节点2 (webapp2)**
   - 端口: 8080
   - 存储: webapp2-storage (10Gi)
   - 节点编号: 2

3. **ESB节点1 (esb1)**
   - 端口: 9090
   - 存储: esb1-storage (10Gi)
   - 节点编号: 1

### 负载均衡

- **Nginx负载均衡器**: 将流量分发到webapp1和webapp2
- **负载均衡算法**: least_conn (最少连接)
- **健康检查**: 支持 `/health` 端点

## 命名规则

详细命名规则请参考 [NAMING_RULES.md](./NAMING_RULES.md)

### 命名格式
```
<应用类型><节点编号>@<命名空间>
```

### 当前资源命名

| 资源类型 | webapp1 | webapp2 | esb1 |
|---------|---------|---------|------|
| Deployment | `webapp1` | `webapp2` | `esb1` |
| Service | `webapp1-svc` | `webapp2-svc` | `esb1-svc` |
| PVC | `webapp1-storage` | `webapp2-storage` | `esb1-storage` |

## 地址分配

### Service地址

Kubernetes Service会自动分配ClusterIP，可通过DNS访问：

| Service | DNS地址 |
|---------|---------|
| webapp1-svc | `webapp1-svc.default.svc.cluster.local:8080` |
| webapp2-svc | `webapp2-svc.default.svc.cluster.local:8080` |
| esb1-svc | `esb1-svc.default.svc.cluster.local:9090` |
| nginx-lb-service | `nginx-lb-service.default.svc.cluster.local:80` |

### Ingress地址

| 应用 | Host | 路径 | 说明 |
|------|------|------|------|
| WebApp | `webapp.example.com` | `/` | 通过nginx负载均衡器访问 |
| ESB | `esb1.example.com` | `/` | ESB独立入口 |

## 部署步骤

### 1. 准备配置文件

确保已创建 `terraform.tfvars` 文件，或使用资源方案配置：

```bash
cd /home/devbox/project/terraform
cp resource-plan.tfvars terraform.tfvars
```

### 2. 修改配置（如需要）

编辑 `terraform.tfvars`，根据需要修改：
- 命名空间
- 镜像版本
- 域名配置
- 存储类名称

### 3. 初始化Terraform

```bash
cd /home/devbox/project/terraform
terraform init
```

### 4. 预览变更

```bash
terraform plan -var-file=resource-plan.tfvars
```

### 5. 应用配置

```bash
terraform apply -var-file=resource-plan.tfvars
```

### 6. 验证部署

```bash
# 查看Deployment状态
kubectl get deployments -n default

# 查看Service
kubectl get services -n default

# 查看Pod状态
kubectl get pods -n default

# 查看PVC
kubectl get pvc -n default

# 查看Ingress
kubectl get ingress -n default
```

## 访问方式

### 内部访问

在Kubernetes集群内部，可以通过Service名称访问：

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

### 外部访问

通过Ingress访问（需要配置DNS或修改hosts文件）：

```bash
# 访问WebApp（通过负载均衡）
curl http://webapp.example.com

# 访问ESB
curl http://esb1.example.com
```

## 架构图

```
                    Internet
                       |
                  [Ingress]
                       |
              [nginx-lb-service]
                       |
            +----------+----------+
            |                     |
      [webapp1-svc]        [webapp2-svc]
            |                     |
        [webapp1]            [webapp2]
        (2C/4G/10G)        (2C/4G/10G)

            [esb1-svc]
                 |
            [esb1]
        (2C/4G/10G)
```

## 扩展指南

### 添加新的WebApp节点

1. 在 `resource-plan.tfvars` 的 `applications` 列表中添加：

```hcl
{
  name           = "webapp3"
  # ... 其他配置
  ports = [
    {
      container_port = 8090  # 新端口
      protocol       = "TCP"
      name           = "http"
    }
  ]
}
```

2. 在 `storage_volumes` 中添加：

```hcl
{
  name          = "webapp3-storage"
  size          = "10Gi"
  storage_class = "sealos-storage"
  access_mode   = "ReadWriteOnce"
  volume_type   = "pvc"
}
```

3. 更新nginx负载均衡器配置，添加webapp3到后端

### 添加新的ESB节点

类似地，添加 `esb2` 配置，使用端口 `9100`。

## 故障排查

### 检查Pod状态

```bash
kubectl describe pod <pod-name> -n default
```

### 检查Service

```bash
kubectl describe service <service-name> -n default
```

### 检查PVC

```bash
kubectl describe pvc <pvc-name> -n default
```

### 查看Nginx日志

```bash
kubectl logs -l app=nginx-lb -n default
```

### 测试负载均衡

```bash
# 多次请求，观察流量分发
for i in {1..10}; do
  curl http://nginx-lb-service:80
  echo ""
done
```

## 注意事项

1. **存储类**: 确保 `sealos-storage` 存储类存在，或修改为实际使用的存储类
2. **镜像**: 当前使用 `nginx:latest`，生产环境建议使用具体版本号
3. **域名**: 需要配置DNS或修改hosts文件指向Ingress Controller的IP
4. **资源限制**: 确保集群有足够的资源（至少6核CPU，12GB内存，30GB存储）
5. **命名空间**: 默认使用 `default` 命名空间，生产环境建议使用专用命名空间

## 清理资源

```bash
terraform destroy -var-file=resource-plan.tfvars
```

## 相关文档

- [命名规则文档](./NAMING_RULES.md)
- [项目结构说明](./PROJECT_STRUCTURE.md)
- [快速开始指南](./QUICKSTART.md)


