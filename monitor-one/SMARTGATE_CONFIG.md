# Bonree SmartGate 配置说明

## 配置参数说明

根据Bonree ONE平台的安装界面，SmartGate需要以下配置参数：

### 必需参数

1. **bonree_account_id** (账号ID)
   - 从安装界面获取
   - 示例：`a00ffdd7-1df9-4f36-ab8b-9cb19d7f9110`

2. **bonree_auth_token** (下载授权Token)
   - 从下载命令的Authorization header获取
   - 示例：`B4276FFF0E3E10B4FD0B24630BC132D830765295C3F9EA9DCFEDC665C765A4060AB946A47FFF9A1F64783D358AE9C5948F`

3. **bonree_upload_url** (数据上报地址)
   - 默认：`https://oneupload.bonree.com/APM`
   - 如果防火墙限制，需要将此地址添加到白名单

### 可选参数

1. **smartgate_version** (SmartGate版本)
   - 默认：`3.5.1`（推荐版本）

2. **network_zone** (网络区域)
   - 默认：`test`
   - 根据实际网络环境配置

3. **env_id** (环境ID)
   - 默认：`default`
   - 用于区分不同环境

## 配置步骤

### 1. 编辑配置文件

编辑 `terraform/monitor-plan.tfvars`：

```hcl
# 启用SmartGate
enable_smartgate = true

# SmartGate版本
smartgate_version = "3.5.1"

# Bonree账号配置（从安装界面获取）
bonree_account_id = "a00ffdd7-1df9-4f36-ab8b-9cb19d7f9110"
bonree_upload_url = "https://oneupload.bonree.com/APM"
bonree_auth_token = "B4276FFF0E3E10B4FD0B24630BC132D830765295C3F9EA9DCFEDC665C765A4060AB946A47FFF9A1F64783D358AE9C5948F"

# 网络区域和环境配置
network_zone = "test"
env_id = "default"
```

### 2. 部署

```bash
cd terraform
terraform apply -var-file=monitor-plan.tfvars
```

### 3. 验证部署

```bash
# 查看Pod状态
kubectl get pods -n monitoring -l app=smartgate

# 查看Pod日志
kubectl logs -n monitoring deployment/bonree-smartgate

# 检查SmartGate进程
kubectl exec -n monitoring deployment/bonree-smartgate -- ps aux | grep smartgate
```

## 安装流程说明

SmartGate的安装流程：

1. **下载安装脚本**
   ```bash
   wget -O Bonree-SmartGate-linux-amd64-3.5.1.sh \
     'https://one.bonree.com/agent/down/Bonree-SmartGate-linux-amd64-3.5.1.sh' \
     --header='Authorization: <TOKEN>'
   ```

2. **配置SmartGate**
   ```bash
   /bin/sh Bonree-SmartGate-linux-amd64-3.5.1.sh config \
     -a "<账号ID>" \
     -u "https://oneupload.bonree.com/APM" \
     --set-network-zone "test" \
     --set-env-id "default"
   ```

3. **启动SmartGate**
   ```bash
   /bin/sh Bonree-SmartGate-linux-amd64-3.5.1.sh start
   ```

## 网络配置

### 防火墙白名单

如果防火墙限制数据上报，需要将以下地址添加到白名单：

- `https://oneupload.bonree.com/APM` - 数据上报地址
- `https://one.bonree.com/agent/down/` - 下载地址

### 网络区域说明

网络区域用于区分不同的网络环境，常见值：
- `test` - 测试环境
- `prod` - 生产环境
- `dev` - 开发环境

## 故障排查

### 下载失败

如果安装脚本下载失败：
1. 检查网络连接
2. 验证授权Token是否正确
3. 检查防火墙设置

### 配置失败

如果配置失败：
1. 检查账号ID是否正确
2. 验证上报地址是否可访问
3. 查看Pod日志获取详细错误信息

### 启动失败

如果SmartGate启动失败：
1. 检查Pod资源是否充足
2. 查看Pod日志
3. 验证配置文件是否正确

## 与Prometheus集成

SmartGate部署后，需要配置Prometheus的remote_write将数据推送到SmartGate。

编辑 `config/prometheus/prometheus.yml`，添加remote_write配置：

```yaml
remote_write:
  - url: "http://bonree-smartgate.<namespace>.svc.cluster.local:8080/api/v1/write"
    queue_config:
      max_samples_per_send: 1000
      max_shards: 200
      capacity: 10000
```

**注意**：需要根据Bonree SmartGate的实际API格式调整remote_write配置。如果SmartGate使用不同的接收端点，请相应调整URL。

## 参考信息

- Bonree ONE平台安装界面
- SmartGate安装文档
- 网络区域说明文档

