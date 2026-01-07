# 快速开始指南

本指南将帮助您快速上手使用 Sealos 平台云资源综合管理 IaC 项目。

## 5分钟快速部署

### 步骤 1: 检查环境

确保已安装以下工具：
- Terraform >= 1.0
- kubectl
- 已配置 Kubernetes 访问权限

```bash
# 检查 Terraform
terraform version

# 检查 kubectl
kubectl version --client

# 检查 Kubernetes 连接
kubectl cluster-info
```

### 步骤 2: 配置项目

```bash
# 进入项目目录
cd /home/devbox/project

# 复制配置文件
cp terraform/terraform.tfvars.example terraform/terraform.tfvars

# 编辑配置文件（根据您的需求修改）
vi terraform/terraform.tfvars
```

### 步骤 3: 初始化并部署

```bash
# 方式1: 使用 Makefile（推荐）
make init
make plan
make apply

# 方式2: 手动执行
cd terraform
terraform init
terraform plan
terraform apply
```

### 步骤 4: 验证部署

```bash
# 查看部署的应用
kubectl get deployments -n default

# 查看服务
kubectl get services -n default

# 查看存储卷
kubectl get pvc -n default

# 查看 Ingress
kubectl get ingress -n default

# 查看 Terraform 输出
cd terraform
terraform output
```

## 最小配置示例

创建一个最小配置来测试项目：

```hcl
# terraform/terraform.tfvars
namespace = "default"

applications = [
  {
    name           = "test-app"
    image          = "nginx:alpine"
    replicas       = 1
    cpu_request    = "100m"
    cpu_limit      = "200m"
    memory_request = "64Mi"
    memory_limit   = "128Mi"
    ports = [
      {
        container_port = 80
        protocol       = "TCP"
        name           = "http"
      }
    ]
    env_vars       = {}
    enable_ingress = false
    volume_mounts  = []
  }
]

storage_volumes = []
ingress_rules   = []
enable_monitoring = false
```

## 常见使用场景

### 场景 1: 部署 Web 应用

```hcl
applications = [
  {
    name           = "web-app"
    image          = "your-registry/web-app:latest"
    replicas       = 3
    cpu_request    = "200m"
    cpu_limit      = "500m"
    memory_request = "256Mi"
    memory_limit   = "512Mi"
    ports = [
      {
        container_port = 8080
        protocol       = "TCP"
        name           = "http"
      }
    ]
    env_vars = {
      DATABASE_URL = "postgresql://..."
      API_KEY      = "your-api-key"
    }
    enable_ingress = true
    ingress_host   = "webapp.yourdomain.com"
    volume_mounts  = []
  }
]

ingress_rules = [
  {
    name        = "web-app-ingress"
    host        = "webapp.yourdomain.com"
    path        = "/"
    service     = "web-app-svc"
    port        = 8080
    tls_enabled = true
  }
]
```

### 场景 2: 部署带存储的应用

```hcl
applications = [
  {
    name           = "app-with-storage"
    image          = "your-app:latest"
    replicas       = 2
    cpu_request    = "100m"
    cpu_limit      = "500m"
    memory_request = "128Mi"
    memory_limit   = "512Mi"
    ports = [
      {
        container_port = 3000
        protocol       = "TCP"
        name           = "http"
      }
    ]
    env_vars = {}
    enable_ingress = false
    volume_mounts = [
      {
        name       = "app-data"
        mount_path = "/app/data"
      }
    ]
  }
]

storage_volumes = [
  {
    name          = "app-data"
    size          = "20Gi"
    storage_class = "sealos-storage"
    access_mode   = "ReadWriteOnce"
    volume_type   = "pvc"
  }
]
```

### 场景 3: 多应用部署

```hcl
applications = [
  {
    name           = "frontend"
    image          = "frontend:latest"
    replicas       = 2
    # ... 其他配置
  },
  {
    name           = "backend"
    image          = "backend:latest"
    replicas       = 3
    # ... 其他配置
  },
  {
    name           = "database"
    image          = "postgres:14"
    replicas       = 1
    # ... 其他配置
  }
]
```

## 清理资源

```bash
# 使用 Makefile
make destroy

# 或手动执行
cd terraform
terraform destroy
```

## 故障排查

### 问题 1: Terraform 初始化失败

**错误**: `Error: Failed to query available provider packages`

**解决**:
```bash
# 检查网络连接
# 或使用代理
export HTTP_PROXY=http://your-proxy:port
export HTTPS_PROXY=http://your-proxy:port
terraform init
```

### 问题 2: Kubernetes 连接失败

**错误**: `Error: Get "https://...": dial tcp: lookup ...`

**解决**:
```bash
# 检查 kubeconfig
kubectl config view

# 测试连接
kubectl cluster-info

# 确认 kubeconfig 路径正确
export KUBECONFIG=~/.kube/config
```

### 问题 3: 资源创建失败

**错误**: `Error: resource quota exceeded`

**解决**:
```bash
# 检查资源配额
kubectl describe quota -n default

# 减少资源配置或增加配额
```

## 下一步

- 查看 [README.md](README.md) 了解完整功能
- 查看 [examples/](examples/) 目录了解更多示例
- 根据实际需求自定义配置

## 获取帮助

如遇问题，请：
1. 查看 Terraform 日志
2. 检查 Kubernetes 事件: `kubectl get events -n default`
3. 查看资源状态: `kubectl describe <resource> -n default`

