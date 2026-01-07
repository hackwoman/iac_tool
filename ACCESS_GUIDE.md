# 资源访问指南

## 问题说明

`webapp.example.com` 和 `esb1.example.com` 是示例域名，需要配置DNS或使用其他方式访问。

## 访问方式

### 方式1：集群内部访问（推荐用于测试）

在集群内部或通过 `kubectl port-forward` 访问：

#### 访问WebApp（通过负载均衡器）

```bash
# 方式1: 直接访问nginx负载均衡器服务
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 然后在另一个终端访问
curl http://localhost:8080
```

#### 访问WebApp节点

```bash
# 访问webapp1
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
curl http://localhost:8081

# 访问webapp2
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
curl http://localhost:8082
```

#### 访问ESB

```bash
# 访问esb1
kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090
curl http://localhost:9090
```

### 方式2：配置hosts文件（用于本地访问）

#### 获取Ingress Controller的IP地址

```bash
# 查看Ingress Controller的Service（需要集群管理员权限）
kubectl get svc -n ingress-nginx  # 或 nginx-ingress 命名空间

# 如果无法查看，可以尝试查看Ingress的详细信息
kubectl describe ingress webapp-lb-ingress -n ns-24maktta
kubectl describe ingress esb1-ingress -n ns-24maktta
```

#### 配置hosts文件

编辑 `/etc/hosts`（Linux/Mac）或 `C:\Windows\System32\drivers\etc\hosts`（Windows）：

```bash
# 使用sudo编辑（Linux/Mac）
sudo nano /etc/hosts

# 添加以下行（将 <INGRESS_IP> 替换为实际的Ingress Controller IP）
<INGRESS_IP> webapp.example.com
<INGRESS_IP> esb1.example.com
```

然后就可以访问：

```bash
curl http://webapp.example.com
curl http://esb1.example.com
```

### 方式3：使用集群内部DNS（在Pod内访问）

如果需要在Pod内访问，可以使用Service的DNS名称：

```bash
# 进入Pod
kubectl exec -it <pod-name> -n ns-24maktta -- /bin/sh

# 在Pod内访问
curl http://nginx-lb-service:80
curl http://webapp1-svc:8080
curl http://webapp2-svc:8080
curl http://esb1-svc:9090
```

### 方式4：使用Ingress的实际域名（如果已配置）

如果您的Ingress Controller已经配置了外部域名，可以查看：

```bash
# 查看Ingress的详细信息
kubectl get ingress -n ns-24maktta -o wide
kubectl describe ingress webapp-lb-ingress -n ns-24maktta
kubectl describe ingress esb1-ingress -n ns-24maktta
```

## 快速测试脚本

创建一个测试脚本 `test-access.sh`：

```bash
#!/bin/bash

echo "=== 测试WebApp访问 ==="
echo "1. 通过nginx负载均衡器访问:"
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 &
PF_PID=$!
sleep 2
curl -s http://localhost:8080 | head -20
kill $PF_PID

echo -e "\n2. 直接访问webapp1:"
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080 &
PF_PID=$!
sleep 2
curl -s http://localhost:8081 | head -20
kill $PF_PID

echo -e "\n3. 直接访问webapp2:"
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080 &
PF_PID=$!
sleep 2
curl -s http://localhost:8082 | head -20
kill $PF_PID

echo -e "\n=== 测试ESB访问 ==="
kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090 &
PF_PID=$!
sleep 2
curl -s http://localhost:9090 | head -20
kill $PF_PID
```

## 服务端点信息

### 内部访问端点

| 服务 | Service名称 | 端口 | DNS地址 |
|------|------------|------|---------|
| Nginx负载均衡器 | nginx-lb-service | 80 | nginx-lb-service.ns-24maktta.svc.cluster.local:80 |
| WebApp节点1 | webapp1-svc | 8080 | webapp1-svc.ns-24maktta.svc.cluster.local:8080 |
| WebApp节点2 | webapp2-svc | 8080 | webapp2-svc.ns-24maktta.svc.cluster.local:8080 |
| ESB节点1 | esb1-svc | 9090 | esb1-svc.ns-24maktta.svc.cluster.local:9090 |

### 外部访问端点（需要配置）

| 应用 | Ingress Host | 路径 | 后端服务 |
|------|-------------|------|---------|
| WebApp | webapp.example.com | / | nginx-lb-service:80 |
| ESB | esb1.example.com | / | esb1-svc:9090 |

## 验证服务状态

```bash
# 检查所有Pod状态
kubectl get pods -n ns-24maktta

# 检查所有Service
kubectl get svc -n ns-24maktta

# 检查所有Ingress
kubectl get ingress -n ns-24maktta

# 检查Pod日志
kubectl logs -n ns-24maktta -l app=webapp1
kubectl logs -n ns-24maktta -l app=webapp2
kubectl logs -n ns-24maktta -l app=esb1
kubectl logs -n ns-24maktta -l app=nginx-lb
```

## 常见问题

### Q: 为什么无法解析 webapp.example.com？

A: 这是示例域名，需要：
1. 配置DNS服务器指向Ingress Controller的IP
2. 或配置本地hosts文件
3. 或使用port-forward在本地访问

### Q: 如何获取Ingress Controller的IP？

A: 
```bash
# 尝试这些命令
kubectl get svc -n ingress-nginx
kubectl get svc -n nginx-ingress
kubectl get svc -A | grep ingress
```

### Q: 如何修改Ingress的域名？

A: 编辑 `terraform/resource-plan.tfvars`：

```hcl
ingress_rules = [
  {
    name        = "webapp-lb-ingress"
    host        = "your-actual-domain.com"  # 修改这里
    path        = "/"
    service     = "nginx-lb-service"
    port        = 80
    tls_enabled = false
  }
]
```

然后运行：
```bash
terraform apply -var-file=resource-plan.tfvars
```

## 推荐访问方式

**开发/测试环境**：使用 `kubectl port-forward`

**生产环境**：
1. 配置真实的域名DNS
2. 配置TLS证书
3. 使用Ingress Controller的LoadBalancer IP

