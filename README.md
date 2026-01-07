# Sealos平台云资源综合管理 IaC 项目

这是一个基于 Terraform 的基础设施即代码（IaC）项目，用于在 Sealos 平台上进行云资源的综合管理和自动化部署。

## 项目简介

Sealos 是一个基于 Kubernetes 的云原生操作系统，提供一站式的云开发平台。本项目通过 Terraform 实现了对 Sealos 平台上各种云资源的统一管理，包括：

- **应用部署管理**：自动化部署和管理容器化应用
- **存储资源管理**：创建和管理持久化存储卷
- **网络配置管理**：配置 Ingress 规则和网络策略
- **监控组件管理**：可选部署监控和观测组件

## 项目结构

```
.
├── terraform/              # Terraform主配置目录
│   ├── main.tf            # 主配置文件
│   ├── variables.tf       # 变量定义
│   ├── outputs.tf         # 输出定义
│   └── terraform.tfvars.example  # 配置示例文件
├── modules/               # Terraform模块目录
│   ├── applications/      # 应用部署模块
│   ├── storage/           # 存储管理模块
│   ├── network/           # 网络配置模块
│   └── monitoring/        # 监控模块
├── examples/              # 示例配置目录
│   └── basic/             # 基础示例
├── .gitignore            # Git忽略文件
└── README.md             # 项目说明文档
```

## 功能特性

### 1. 应用部署管理
- 支持多应用同时部署
- 可配置资源限制（CPU、内存）
- 支持环境变量配置
- 支持存储卷挂载
- 自动创建 Service 资源

### 2. 存储资源管理
- 创建持久化存储卷（PVC）
- 支持多种存储类
- 可配置访问模式（ReadWriteOnce、ReadWriteMany等）

### 3. 网络配置管理
- 配置 Ingress 规则
- 支持 TLS/SSL 证书
- 支持路径重写和路由规则

### 4. 监控组件（可选）
- 可选的监控组件部署
- 支持 Prometheus、Grafana 等

## 快速开始

### 前置要求

1. **安装 Terraform**
   ```bash
   # 下载并安装 Terraform
   wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
   unzip terraform_1.6.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

2. **配置 Kubernetes 访问**
   ```bash
   # 确保已配置 kubeconfig
   kubectl config view
   ```

### 使用步骤

1. **克隆或进入项目目录**
   ```bash
   cd /home/devbox/project
   ```

2. **复制配置文件**
   ```bash
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   ```

3. **编辑配置文件**
   ```bash
   # 根据实际需求修改 terraform/terraform.tfvars
   vi terraform/terraform.tfvars
   ```

4. **初始化 Terraform**
   ```bash
   cd terraform
   terraform init
   ```

5. **预览变更**
   ```bash
   terraform plan
   ```

6. **应用配置**
   ```bash
   terraform apply
   ```

7. **查看输出**
   ```bash
   terraform output
   ```

## 配置说明

### 应用配置示例

```hcl
applications = [
  {
    name           = "web-app"
    image          = "nginx:latest"
    replicas       = 2
    cpu_request    = "100m"
    cpu_limit      = "500m"
    memory_request = "128Mi"
    memory_limit   = "512Mi"
    ports = [
      {
        container_port = 80
        protocol       = "TCP"
        name           = "http"
      }
    ]
    env_vars = {
      ENV = "production"
    }
    enable_ingress = true
    ingress_host   = "web-app.example.com"
  }
]
```

### 存储配置示例

```hcl
storage_volumes = [
  {
    name          = "app-data"
    size          = "10Gi"
    storage_class = "sealos-storage"
    access_mode   = "ReadWriteOnce"
    volume_type   = "pvc"
  }
]
```

### Ingress配置示例

```hcl
ingress_rules = [
  {
    name        = "web-app-ingress"
    host        = "web-app.example.com"
    path        = "/"
    service     = "web-app-svc"
    port        = 80
    tls_enabled = true
  }
]
```

## 常用命令

```bash
# 初始化
terraform init

# 格式化代码
terraform fmt

# 验证配置
terraform validate

# 预览变更
terraform plan

# 应用变更
terraform apply

# 销毁资源
terraform destroy

# 查看状态
terraform show

# 查看输出
terraform output
```

## 模块说明

### applications 模块
管理应用部署，包括 Deployment 和 Service 资源。

### storage 模块
管理持久化存储卷（PVC）的创建和配置。

### network 模块
管理 Ingress 规则和网络配置。

### monitoring 模块
可选部署监控组件，用于应用监控和观测。

## 最佳实践

1. **版本控制**：将 Terraform 配置文件纳入版本控制
2. **状态管理**：使用远程后端存储 Terraform 状态（如 S3、OSS）
3. **模块化设计**：使用模块提高代码复用性
4. **环境隔离**：为不同环境（dev、staging、prod）创建不同的配置文件
5. **敏感信息**：使用 Terraform 变量或密钥管理服务，不要硬编码敏感信息

## 注意事项

1. 确保已正确配置 Kubernetes 访问权限
2. 根据实际 Sealos 平台环境调整存储类和 Ingress 控制器
3. 在生产环境使用前，请在测试环境充分验证
4. 定期备份 Terraform 状态文件

## 故障排查

### 常见问题

1. **Provider 初始化失败**
   - 检查 kubeconfig 配置是否正确
   - 确认 Kubernetes 集群可访问

2. **资源创建失败**
   - 检查命名空间是否存在
   - 确认有足够的资源配额
   - 查看 Kubernetes 事件日志

3. **Ingress 不生效**
   - 确认 Ingress 控制器已安装
   - 检查 DNS 配置是否正确

## 贡献指南

欢迎提交 Issue 和 Pull Request 来改进本项目。

## 许可证

MIT License

## 相关链接

- [Sealos 官方文档](https://sealos.run/docs)
- [Terraform 官方文档](https://www.terraform.io/docs)
- [Kubernetes 官方文档](https://kubernetes.io/docs)

