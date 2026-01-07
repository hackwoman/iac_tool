# 自定义HTML主页使用指南

## 概述

已为每个应用节点创建了独特的HTML主页，方便在测试时区分不同的节点：

- **WebApp Node 1**: 紫色渐变主题 🚀
- **WebApp Node 2**: 粉色渐变主题 🎯  
- **ESB Node 1**: 黄粉渐变主题 🔌

## 文件结构

```
/home/devbox/project/
├── webapp1/
│   └── index.html    # WebApp节点1的主页（紫色主题）
├── webapp2/
│   └── index.html    # WebApp节点2的主页（粉色主题）
├── esb1/
│   └── index.html    # ESB节点1的主页（黄粉渐变主题）
└── terraform/
    └── resource-plan-with-html.tfvars  # 包含HTML的配置文件
```

## 部署步骤

### 方式1：使用自动部署脚本（推荐）

```bash
cd /home/devbox/project
./deploy-with-custom-html.sh
```

### 方式2：手动部署

```bash
cd /home/devbox/project/terraform

# 清理现有资源
terraform destroy -var-file=resource-plan-no-storage.tfvars -auto-approve

# 使用自定义HTML配置部署
terraform apply -var-file=resource-plan-with-html.tfvars
```

## 测试访问

### 1. 直接访问各个节点

#### WebApp Node 1（紫色主题）
```bash
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
# 在浏览器访问: http://localhost:8081
```

#### WebApp Node 2（粉色主题）
```bash
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
# 在浏览器访问: http://localhost:8082
```

#### ESB Node 1（黄粉渐变主题）
```bash
kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090
# 在浏览器访问: http://localhost:9090
```

### 2. 通过负载均衡器访问

```bash
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
# 在浏览器访问: http://localhost:8080
```

**注意**: 通过负载均衡器访问时，会随机分发到webapp1或webapp2。多次刷新页面可以看到不同的节点（不同的颜色主题）。

## 页面特点

### WebApp Node 1
- **颜色**: 紫色渐变 (#667eea → #764ba2)
- **标识**: 🚀 图标
- **节点编号**: 1
- **显示信息**: 应用类型、端口、状态、资源配置

### WebApp Node 2
- **颜色**: 粉色渐变 (#f093fb → #f5576c)
- **标识**: 🎯 图标
- **节点编号**: 2
- **显示信息**: 应用类型、端口、状态、资源配置

### ESB Node 1
- **颜色**: 黄粉渐变 (#fa709a → #fee140)
- **标识**: 🔌 图标
- **节点编号**: 1
- **显示信息**: 应用类型（ESB）、端口、状态、资源配置

## 功能特性

所有页面都包含：
- ✅ 实时时钟显示
- ✅ 响应式设计（适配不同屏幕）
- ✅ 现代化UI设计（毛玻璃效果）
- ✅ 清晰的应用标识和节点信息
- ✅ 不同的颜色主题便于区分

## 验证负载均衡

要验证nginx负载均衡是否正常工作：

```bash
# 启动port-forward
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 多次访问，观察页面变化
for i in {1..10}; do
  echo "请求 $i:"
  curl -s http://localhost:8080 | grep -o "WebApp Node [12]" | head -1
  sleep 1
done
```

## 自定义修改

如果需要修改HTML页面：

1. 编辑对应的HTML文件：
   - `webapp1/index.html`
   - `webapp2/index.html`
   - `esb1/index.html`

2. 重新部署：
   ```bash
   cd /home/devbox/project/terraform
   terraform apply -var-file=resource-plan-with-html.tfvars
   ```

3. 等待Pod重启（会自动重新加载ConfigMap）

## 故障排查

### 问题：页面显示默认nginx欢迎页面

**原因**: ConfigMap未正确挂载或HTML未加载

**解决**:
```bash
# 检查ConfigMap
kubectl get configmap -n ns-24maktta | grep html

# 检查Pod挂载
kubectl describe pod <pod-name> -n ns-24maktta | grep -A 5 "Mounts"

# 查看Pod内文件
kubectl exec -n ns-24maktta <pod-name> -- ls -la /usr/share/nginx/html/
```

### 问题：页面无法访问

**解决**:
```bash
# 检查Pod状态
kubectl get pods -n ns-24maktta

# 检查Service
kubectl get svc -n ns-24maktta

# 查看Pod日志
kubectl logs -n ns-24maktta <pod-name>
```

## 快速测试脚本

已创建测试脚本 `test-all-services.sh`：

```bash
cd /home/devbox/project
./test-all-services.sh
```

该脚本会自动测试所有服务并显示响应内容。

