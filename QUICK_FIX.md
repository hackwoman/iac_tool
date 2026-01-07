# 快速修复指南

## 当前问题

1. **存储类不存在**: `sealos-storage` 存储类不存在，导致PVC无法创建
2. **Deployment未创建**: 因为PVC未创建，webapp1、webapp2、esb1的Deployment无法创建
3. **502错误**: nginx负载均衡器可以访问，但后端服务不存在

## 解决方案

### 方案1：暂时移除存储配置（快速测试）

编辑 `terraform/resource-plan.tfvars`，暂时移除存储挂载：

```hcl
applications = [
  {
    name           = "webapp1"
    # ... 其他配置保持不变
    volume_mounts = []  # 暂时移除
  },
  {
    name           = "webapp2"
    # ... 其他配置保持不变
    volume_mounts = []  # 暂时移除
  },
  {
    name           = "esb1"
    # ... 其他配置保持不变
    volume_mounts = []  # 暂时移除
  }
]

# 也暂时移除存储卷配置
storage_volumes = []
```

然后重新部署：

```bash
cd /home/devbox/project/terraform
terraform destroy -var-file=resource-plan.tfvars -auto-approve
terraform apply -var-file=resource-plan.tfvars
```

### 方案2：查找并使用正确的存储类

如果您有权限查看存储类，运行：

```bash
# 需要集群管理员权限
kubectl get storageclass

# 或者查看PVC的详细信息
kubectl describe pvc webapp1-storage -n ns-24maktta
```

然后修改 `resource-plan.tfvars`：

```hcl
storage_volumes = [
  {
    name          = "webapp1-storage"
    size          = "10Gi"
    storage_class = "your-actual-storage-class"  # 替换为实际存在的存储类
    access_mode   = "ReadWriteOnce"
    volume_type   = "pvc"
  }
  # ... 其他存储卷
]
```

### 方案3：使用默认存储类

如果集群有默认存储类，可以移除 `storage_class_name`：

修改 `modules/storage/main.tf`：

```hcl
spec {
  access_modes = [each.value.access_mode]
  # storage_class_name = each.value.storage_class  # 注释掉这行，使用默认存储类

  resources {
    requests = {
      storage = each.value.size
    }
  }
}
```

## 当前可用的服务

目前只有以下服务可用：

- ✅ **nginx-lb-service**: 负载均衡器（但后端服务不存在）
- ✅ **nginx-lb Pod**: 运行正常

## 测试访问（当前状态）

由于webapp Pod不存在，nginx负载均衡器会返回502错误，这是正常的。

要测试nginx负载均衡器本身：

```bash
# 测试nginx负载均衡器的健康检查端点
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 &
sleep 2
curl http://localhost:8080/health
# 应该返回: healthy
```

## 推荐操作步骤

1. **立即修复（移除存储）**：
   ```bash
   # 编辑配置文件，移除volume_mounts和storage_volumes
   # 然后重新部署
   cd /home/devbox/project/terraform
   terraform apply -var-file=resource-plan.tfvars
   ```

2. **验证部署**：
   ```bash
   kubectl get pods -n ns-24maktta
   kubectl get svc -n ns-24maktta
   ```

3. **测试访问**：
   ```bash
   kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
   # 在另一个终端
   curl http://localhost:8080
   ```

## 关于DNS问题

`webapp.example.com` 无法解析是正常的，因为这是示例域名。使用以下方式访问：

1. **port-forward**（推荐用于测试）：
   ```bash
   kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
   curl http://localhost:8080
   ```

2. **配置hosts文件**（需要Ingress Controller的IP）：
   ```bash
   # 获取Ingress IP（需要权限）
   # 然后添加到 /etc/hosts
   echo "<INGRESS_IP> webapp.example.com" | sudo tee -a /etc/hosts
   ```

