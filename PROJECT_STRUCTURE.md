# 项目结构说明

本文档详细说明了 Sealos 平台云资源综合管理 IaC 项目的目录结构和文件用途。

## 目录结构

```
/home/devbox/project/
├── terraform/                          # Terraform 主配置目录
│   ├── main.tf                        # 主配置文件，定义 providers 和模块调用
│   ├── variables.tf                   # 变量定义文件
│   ├── outputs.tf                     # 输出定义文件
│   └── terraform.tfvars.example      # 配置示例文件（需复制为 terraform.tfvars）
│
├── modules/                            # Terraform 模块目录
│   ├── applications/                  # 应用部署模块
│   │   ├── main.tf                   # 应用部署主逻辑（Deployment + Service）
│   │   ├── variables.tf              # 模块变量定义
│   │   └── outputs.tf                # 模块输出定义
│   │
│   ├── storage/                       # 存储管理模块
│   │   ├── main.tf                   # 存储卷创建逻辑（PVC）
│   │   ├── variables.tf              # 模块变量定义
│   │   └── outputs.tf                # 模块输出定义
│   │
│   ├── network/                       # 网络配置模块
│   │   ├── main.tf                   # Ingress 规则配置
│   │   ├── variables.tf              # 模块变量定义
│   │   └── outputs.tf                # 模块输出定义
│   │
│   └── monitoring/                    # 监控模块（可选）
│       ├── main.tf                   # 监控组件配置
│       └── variables.tf              # 模块变量定义
│
├── examples/                           # 示例配置目录
│   └── basic/                         # 基础示例
│       └── main.tf                   # 简单部署示例
│
├── .gitignore                         # Git 忽略文件配置
├── Makefile                           # 便捷命令脚本
├── README.md                          # 项目主文档
├── QUICKSTART.md                      # 快速开始指南
└── PROJECT_STRUCTURE.md               # 本文件：项目结构说明
```

## 文件说明

### Terraform 主配置

#### `terraform/main.tf`
- **用途**: 主入口文件
- **内容**:
  - Terraform 版本和 Provider 配置
  - Kubernetes 和 Helm Provider 初始化
  - 调用各个功能模块
- **关键配置**:
  - Kubernetes Provider: 连接 Sealos 集群
  - Helm Provider: 用于部署 Helm Charts（如监控组件）

#### `terraform/variables.tf`
- **用途**: 定义所有可配置变量
- **主要变量**:
  - `kubeconfig_path`: Kubernetes 配置文件路径
  - `namespace`: 目标命名空间
  - `applications`: 应用配置列表
  - `storage_volumes`: 存储卷配置列表
  - `ingress_rules`: Ingress 规则配置
  - `enable_monitoring`: 是否启用监控

#### `terraform/outputs.tf`
- **用途**: 定义输出值
- **输出内容**:
  - 部署的应用信息
  - 创建的存储卷信息
  - Ingress 端点信息

#### `terraform/terraform.tfvars.example`
- **用途**: 配置示例文件
- **说明**: 用户需复制此文件为 `terraform.tfvars` 并修改配置

### 模块说明

#### `modules/applications/`
管理应用部署的完整生命周期：
- **Deployment**: 创建和管理容器化应用
- **Service**: 创建服务以暴露应用
- **功能**:
  - 支持多副本部署
  - 资源限制配置（CPU、内存）
  - 环境变量配置
  - 端口映射
  - 存储卷挂载

#### `modules/storage/`
管理持久化存储：
- **PersistentVolumeClaim**: 创建存储卷声明
- **功能**:
  - 支持多种存储类
  - 可配置存储大小
  - 支持不同访问模式

#### `modules/network/`
管理网络配置：
- **Ingress**: 配置外部访问规则
- **功能**:
  - 域名路由配置
  - TLS/SSL 支持
  - 路径重写规则

#### `modules/monitoring/`
可选监控组件：
- **ConfigMap**: 监控配置
- **扩展性**: 可添加 Prometheus、Grafana 等

### 示例和工具

#### `examples/basic/main.tf`
- **用途**: 展示如何使用本项目
- **内容**: 简单的 Web 应用部署示例

#### `Makefile`
- **用途**: 提供便捷命令
- **命令**:
  - `make init`: 初始化 Terraform
  - `make plan`: 预览变更
  - `make apply`: 应用配置
  - `make destroy`: 销毁资源
  - `make validate`: 验证配置
  - `make fmt`: 格式化代码

#### `.gitignore`
- **用途**: 忽略不需要版本控制的文件
- **忽略内容**:
  - Terraform 状态文件
  - 敏感配置文件（*.tfvars）
  - IDE 配置文件

## 工作流程

### 1. 初始化阶段
```bash
cd terraform
terraform init
```
- 下载 Provider 插件
- 初始化后端（如配置）

### 2. 配置阶段
```bash
cp terraform.tfvars.example terraform.tfvars
# 编辑 terraform.tfvars
```
- 根据需求配置变量

### 3. 规划阶段
```bash
terraform plan
```
- 预览将要创建的资源
- 检查配置正确性

### 4. 应用阶段
```bash
terraform apply
```
- 创建实际资源
- 更新状态文件

### 5. 管理阶段
```bash
terraform output    # 查看输出
terraform show      # 查看状态
terraform destroy   # 清理资源
```

## 模块调用关系

```
terraform/main.tf
├── module.applications
│   └── 创建 Deployment + Service
├── module.storage
│   └── 创建 PVC
├── module.network
│   └── 创建 Ingress
└── module.monitoring (可选)
    └── 创建监控配置
```

## 扩展指南

### 添加新模块

1. 在 `modules/` 下创建新目录
2. 创建 `main.tf`、`variables.tf`、`outputs.tf`
3. 在 `terraform/main.tf` 中调用新模块
4. 在 `terraform/variables.tf` 中添加相关变量

### 添加新功能

1. 在相应模块的 `main.tf` 中添加资源定义
2. 在 `variables.tf` 中添加配置变量
3. 在 `outputs.tf` 中添加输出值
4. 更新文档

## 最佳实践

1. **模块化设计**: 每个功能独立成模块，便于复用
2. **变量化配置**: 所有配置通过变量传入，提高灵活性
3. **输出管理**: 通过 outputs 暴露重要信息
4. **版本控制**: 配置文件纳入版本控制，状态文件使用远程后端
5. **文档完善**: 每个模块和文件都有清晰说明

## 注意事项

- `terraform.tfvars` 包含敏感信息，不应提交到版本控制
- Terraform 状态文件应使用远程后端存储
- 生产环境建议使用环境隔离（dev/staging/prod）
- 定期备份 Terraform 状态文件


