# Kubernetes 配置快速指南

## ✅ 已完成

- ✓ Terraform v1.6.0 已安装
- ✓ kubectl v1.35.0 已安装
- ✓ 配置脚本已准备就绪

## 📋 下一步：配置 Kubernetes 访问

### 方式 1: 使用配置脚本（推荐）

运行交互式配置脚本：

```bash
bash scripts/setup-kubeconfig.sh
```

脚本会引导您完成配置，支持以下方式：
- 从文件导入 kubeconfig
- 手动粘贴 kubeconfig 内容
- 从环境变量读取

### 方式 2: 手动配置

#### 步骤 1: 获取 kubeconfig

从 Sealos 控制台下载 kubeconfig：
1. 登录 https://cloud.sealos.io
2. 进入"集群管理"
3. 下载 kubeconfig 文件

#### 步骤 2: 放置配置文件

```bash
# 创建目录
mkdir -p ~/.kube

# 复制 kubeconfig 文件
cp /path/to/your/kubeconfig ~/.kube/config

# 设置权限
chmod 600 ~/.kube/config
```

#### 步骤 3: 验证配置

```bash
# 测试连接
kubectl cluster-info

# 查看集群信息
kubectl get nodes

# 查看命名空间
kubectl get namespaces
```

## 🔍 验证 Terraform 配置

配置完 Kubernetes 后，验证 Terraform：

```bash
cd terraform

# 初始化（如果还没初始化）
terraform init

# 验证配置
terraform validate

# 预览（使用示例配置）
terraform plan
```

## 📚 详细文档

- 获取 kubeconfig 的详细方法：查看 `scripts/get-sealos-kubeconfig.md`
- 项目使用说明：查看 `README.md`
- 快速开始：查看 `QUICKSTART.md`

## ⚠️ 注意事项

1. **权限要求**: 确保您的 Sealos 账号有集群管理权限
2. **网络连接**: 确保可以访问 Sealos 集群的 API 服务器
3. **配置文件安全**: kubeconfig 包含敏感信息，不要提交到版本控制

## 🚀 配置完成后

配置完成后，您可以：

```bash
# 1. 准备配置文件
cp terraform/terraform.tfvars.example terraform/terraform.tfvars

# 2. 编辑配置
vi terraform/terraform.tfvars

# 3. 部署资源
cd terraform
terraform plan
terraform apply
```


