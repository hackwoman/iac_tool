# 如何获取 Sealos Kubernetes 配置

在 Sealos 平台上，您可以通过以下方式获取 kubeconfig 文件：

## 方法 1: 从 Sealos 控制台下载（推荐）

1. **登录 Sealos 控制台**
   - 访问 Sealos 平台：https://cloud.sealos.io
   - 使用您的账号登录

2. **进入集群管理**
   - 点击左侧菜单的"集群管理"或"Cluster"
   - 选择您要管理的集群

3. **下载 kubeconfig**
   - 在集群详情页面，找到"kubeconfig"或"下载配置"按钮
   - 点击下载，会得到一个 `kubeconfig` 或 `config` 文件

4. **使用配置脚本**
   ```bash
   # 运行配置脚本，选择方式 1
   bash scripts/setup-kubeconfig.sh
   # 然后输入下载的 kubeconfig 文件路径
   ```

## 方法 2: 使用 Sealos CLI

如果您安装了 Sealos CLI：

```bash
# 安装 Sealos CLI（如果未安装）
wget https://github.com/labring/sealos/releases/download/v4.3.0/sealos_4.3.0_linux_amd64.tar.gz
tar -xzf sealos_4.3.0_linux_amd64.tar.gz
sudo mv sealos /usr/local/bin/

# 登录 Sealos
sealos login

# 获取 kubeconfig
sealos kubeconfig > ~/.kube/config
```

## 方法 3: 在 Sealos Devbox 中

如果您在 Sealos Devbox 环境中：

1. **检查环境变量**
   ```bash
   env | grep KUBE
   ```

2. **检查默认配置位置**
   ```bash
   ls -la ~/.kube/
   ls -la /root/.kube/  # 如果是 root 用户
   ```

3. **从 Sealos API 获取**
   - 在 Sealos 控制台的"个人设置"或"API密钥"中
   - 可以获取访问令牌
   - 使用令牌通过 API 获取 kubeconfig

## 方法 4: 手动配置

如果您知道集群的 API 服务器地址和认证信息：

1. **创建 kubeconfig 文件**
   ```bash
   mkdir -p ~/.kube
   vi ~/.kube/config
   ```

2. **配置内容模板**
   ```yaml
   apiVersion: v1
   kind: Config
   clusters:
   - cluster:
       server: https://your-cluster-api-server:6443
       certificate-authority-data: <base64-encoded-ca-cert>
     name: sealos-cluster
   contexts:
   - context:
       cluster: sealos-cluster
       user: sealos-user
     name: sealos-context
   current-context: sealos-context
   users:
   - name: sealos-user
     user:
       token: <your-access-token>
   ```

## 验证配置

配置完成后，验证连接：

```bash
# 测试连接
kubectl cluster-info

# 查看集群节点
kubectl get nodes

# 查看命名空间
kubectl get namespaces

# 查看当前上下文
kubectl config current-context
```

## 常见问题

### 问题 1: 权限不足
**解决**: 确保您的 Sealos 账号有集群访问权限

### 问题 2: 证书验证失败
**解决**: 检查证书是否正确，或使用 `insecure-skip-tls-verify: true`（仅用于测试）

### 问题 3: 连接超时
**解决**: 
- 检查网络连接
- 确认 API 服务器地址正确
- 检查防火墙设置

## 下一步

配置完成后，您可以：

1. **初始化 Terraform**
   ```bash
   cd terraform
   terraform init
   ```

2. **测试 Terraform 配置**
   ```bash
   terraform plan
   ```

3. **开始部署资源**
   ```bash
   terraform apply
   ```


