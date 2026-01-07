# 故障排查指南

## 常见错误及解决方案

### 错误：PVC创建超时 / Deployment找不到存储卷

#### 错误信息
```
Error: Failed to create deployment: Deployment.apps "webapp1" is invalid: 
spec.template.spec.containers[0].volumeMounts[0].name: Not found: "webapp1-storage"

Error: client rate limiter Wait returned an error: context deadline exceeded
```

#### 原因
1. PVC创建时间过长，超过了Terraform的默认超时时间
2. Deployment在PVC创建完成之前就尝试创建，导致找不到存储卷
3. 存储类配置问题或存储系统响应慢

#### 解决方案

**方案1：检查PVC状态**

```bash
# 查看PVC状态
kubectl get pvc -n ns-24maktta

# 查看PVC详细信息
kubectl describe pvc <pvc-name> -n ns-24maktta

# 检查存储类是否存在
kubectl get storageclass
```

**方案2：修改存储类**

如果存储类不存在或有问题，修改 `resource-plan.tfvars`：

```hcl
storage_volumes = [
  {
    name          = "webapp1-storage"
    size          = "10Gi"
    storage_class = "your-actual-storage-class"  # 修改为实际存在的存储类
    access_mode   = "ReadWriteOnce"
    volume_type   = "pvc"
  }
]
```

**方案3：临时移除存储（测试用）**

如果存储不是必需的，可以临时移除volume_mounts配置：

```hcl
applications = [
  {
    name = "webapp1"
    # ... 其他配置
    volume_mounts = []  # 临时移除
  }
]
```

**方案4：增加超时时间**

在 `modules/storage/main.tf` 中可以添加timeouts（但当前配置已使用wait_until_bound）

**方案5：手动创建PVC后重新部署**

```bash
# 手动检查并创建PVC
kubectl apply -f - <<EOF
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: webapp1-storage
  namespace: ns-24maktta
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: sealos-storage
  resources:
    requests:
      storage: 10Gi
EOF

# 然后重新运行terraform apply
```

#### 已修复的问题

已更新代码确保：
1. Storage模块在Applications模块之前创建
2. Applications模块显式依赖Storage模块
3. Deployment正确配置了volume引用PVC

### 错误：命名空间权限不足

#### 错误信息
```
Error: namespaces "default" is forbidden: User "system:serviceaccount:user-system:24maktta" cannot get resource "namespaces" in API group "" in the namespace "default"
```

#### 原因
1. 当前服务账户没有权限访问指定的命名空间
2. Terraform尝试查询命名空间是否存在，但用户没有该权限

#### 解决方案

**方案1：修改命名空间配置（推荐）**

编辑 `terraform/resource-plan.tfvars` 文件，将命名空间改为您有权限的命名空间：

```hcl
namespace = "ns-24maktta"  # 使用您有权限的命名空间
```

**方案2：使用环境变量**

在运行terraform命令时指定命名空间：

```bash
terraform apply -var="namespace=ns-24maktta" -var-file=resource-plan.tfvars
```

**方案3：检查命名空间权限**

确认您有权限访问的命名空间：

```bash
kubectl get namespaces
kubectl auth can-i get namespaces --namespace=default
```

#### 已修复的问题

已移除 `main.tf` 中未使用的 `data.kubernetes_namespace.current` 数据源，避免权限检查问题。

### 错误：存储类不存在

#### 错误信息
```
Error: persistentvolumeclaims "xxx-storage" is invalid: spec.storageClassName: Invalid value: "sealos-storage"
```

#### 解决方案

1. 检查可用的存储类：
```bash
kubectl get storageclass
```

2. 修改 `resource-plan.tfvars` 中的存储类名称：
```hcl
storage_volumes = [
  {
    name          = "webapp1-storage"
    size          = "10Gi"
    storage_class = "your-storage-class-name"  # 修改为实际存在的存储类
    access_mode   = "ReadWriteOnce"
    volume_type   = "pvc"
  }
]
```

### 错误：镜像拉取失败

#### 错误信息
```
Error: ImagePullBackOff
```

#### 解决方案

1. 检查镜像是否存在：
```bash
docker pull nginx:latest
```

2. 如果使用私有镜像仓库，需要配置镜像拉取密钥：
   - 在 `applications` 配置中添加 `image_pull_secrets`

3. 检查网络连接和镜像仓库访问权限

### 错误：资源配额不足

#### 错误信息
```
Error: pods "xxx" is forbidden: exceeded quota
```

#### 解决方案

1. 检查命名空间的资源配额：
```bash
kubectl describe quota -n <namespace>
```

2. 减少资源配置或请求管理员增加配额

3. 检查集群资源：
```bash
kubectl top nodes
kubectl top pods -n <namespace>
```

## 验证步骤

### 1. 检查配置

```bash
cd /home/devbox/project/terraform
terraform validate
```

### 2. 预览变更

```bash
terraform plan -var-file=resource-plan.tfvars
```

### 3. 检查权限

```bash
# 检查命名空间权限
kubectl auth can-i create deployments --namespace=<your-namespace>
kubectl auth can-i create services --namespace=<your-namespace>
kubectl auth can-i create pvc --namespace=<your-namespace>
kubectl auth can-i create ingress --namespace=<your-namespace>
```

### 4. 检查资源状态

```bash
# 查看所有资源
kubectl get all -n <your-namespace>
kubectl get pvc -n <your-namespace>
kubectl get ingress -n <your-namespace>
```

## 调试技巧

### 查看详细错误信息

```bash
# 查看Pod详细信息
kubectl describe pod <pod-name> -n <namespace>

# 查看Pod日志
kubectl logs <pod-name> -n <namespace>

# 查看Service详细信息
kubectl describe service <service-name> -n <namespace>

# 查看Ingress详细信息
kubectl describe ingress <ingress-name> -n <namespace>
```

### 测试连接

```bash
# 在Pod内测试Service连接
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup webapp1-svc

# 测试端口连通性
kubectl run -it --rm debug --image=busybox --restart=Never -- wget -O- http://webapp1-svc:8080
```

## 快速修复命令

### 重新应用配置

```bash
cd /home/devbox/project/terraform
terraform apply -var-file=resource-plan.tfvars -auto-approve
```

### 清理并重新部署

```bash
# 清理资源
terraform destroy -var-file=resource-plan.tfvars -auto-approve

# 重新部署
terraform apply -var-file=resource-plan.tfvars
```

### 强制替换资源

如果某个资源卡住，可以强制替换：

```bash
terraform apply -var-file=resource-plan.tfvars -replace=kubernetes_deployment.app[\"webapp1\"]
```

## 获取帮助

如果问题仍然存在，请提供以下信息：

1. 完整的错误信息
2. Terraform版本：`terraform version`
3. Kubernetes版本：`kubectl version`
4. 命名空间配置
5. 权限检查结果

```bash
# 收集诊断信息
kubectl get namespaces
kubectl get storageclass
kubectl auth can-i --list --namespace=<your-namespace>
terraform version
```

