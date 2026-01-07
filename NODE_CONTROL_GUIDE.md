# 节点控制指南

## 概述

在Kubernetes中，可以通过调整Deployment的副本数来控制节点的"开关"状态：
- **关机**：将副本数设置为0，Pod会被停止但不删除
- **开机**：将副本数恢复为1，Pod会重新启动

## 方法1：使用 kubectl scale（快速临时方法）

### 关闭节点

```bash
# 关闭 webapp1
kubectl scale deployment/webapp1 --replicas=0 -n ns-24maktta

# 关闭 webapp2
kubectl scale deployment/webapp2 --replicas=0 -n ns-24maktta

# 关闭 esb1
kubectl scale deployment/esb1 --replicas=0 -n ns-24maktta

# 关闭负载均衡器
kubectl scale deployment/nginx-lb --replicas=0 -n ns-24maktta
```

### 启动节点

```bash
# 启动 webapp1
kubectl scale deployment/webapp1 --replicas=1 -n ns-24maktta

# 启动 webapp2
kubectl scale deployment/webapp2 --replicas=1 -n ns-24maktta

# 启动 esb1
kubectl scale deployment/esb1 --replicas=1 -n ns-24maktta

# 启动负载均衡器
kubectl scale deployment/nginx-lb --replicas=1 -n ns-24maktta
```

### 查看节点状态

```bash
# 查看所有Deployment的副本数
kubectl get deployments -n ns-24maktta

# 查看Pod状态
kubectl get pods -n ns-24maktta

# 查看特定节点的详细信息
kubectl describe deployment/webapp1 -n ns-24maktta
```

## 方法2：使用 Terraform（持久化方法）

### 修改配置文件

编辑 `terraform/resource-plan-no-storage.tfvars`，修改 `replicas` 字段：

```hcl
applications = [
  {
    name           = "webapp1"
    image          = "nginx:latest"
    replicas       = 0  # 设置为0关闭，设置为1开启
    # ... 其他配置
  },
  {
    name           = "webapp2"
    image          = "nginx:latest"
    replicas       = 1  # 设置为0关闭，设置为1开启
    # ... 其他配置
  },
  {
    name           = "esb1"
    image          = "node:18-alpine"
    replicas       = 1  # 设置为0关闭，设置为1开启
    # ... 其他配置
  }
]
```

### 应用更改

```bash
cd /home/devbox/project/terraform
terraform apply -var-file=resource-plan-no-storage.tfvars
```

## 使用场景

### 场景1：测试负载均衡故障转移

1. 关闭 webapp1：
   ```bash
   kubectl scale deployment/webapp1 --replicas=0 -n ns-24maktta
   ```

2. 访问负载均衡器，应该只能访问到 webapp2

3. 重新启动 webapp1：
   ```bash
   kubectl scale deployment/webapp1 --replicas=1 -n ns-24maktta
   ```

### 场景2：维护模式

1. 关闭所有节点：
   ```bash
   kubectl scale deployment/webapp1 --replicas=0 -n ns-24maktta
   kubectl scale deployment/webapp2 --replicas=0 -n ns-24maktta
   kubectl scale deployment/esb1 --replicas=0 -n ns-24maktta
   ```

2. 进行维护操作

3. 重新启动所有节点：
   ```bash
   kubectl scale deployment/webapp1 --replicas=1 -n ns-24maktta
   kubectl scale deployment/webapp2 --replicas=1 -n ns-24maktta
   kubectl scale deployment/esb1 --replicas=1 -n ns-24maktta
   ```

### 场景3：资源节省

在非工作时间关闭部分节点以节省资源：

```bash
# 关闭一个webapp节点
kubectl scale deployment/webapp2 --replicas=0 -n ns-24maktta
```

## 注意事项

1. **数据持久化**：
   - 使用 `kubectl scale` 是临时操作，重启集群或重新应用Terraform会恢复原配置
   - 使用 Terraform 修改是持久化的，会保存到配置文件中

2. **服务可用性**：
   - 关闭节点后，该节点的服务将不可用
   - 负载均衡器会自动检测后端不可用，但可能需要几秒钟

3. **Pod状态**：
   - 副本数为0时，Pod会被终止但Deployment资源仍然存在
   - 重新设置为1时，Pod会重新创建

4. **存储卷**：
   - 关闭节点不会删除PVC（持久卷声明）
   - 数据会保留，重启后可以继续使用

## 快速命令脚本

创建便捷脚本 `node-control.sh`：

```bash
#!/bin/bash
# 节点控制脚本

NAMESPACE="ns-24maktta"

case "$1" in
  stop-webapp1)
    kubectl scale deployment/webapp1 --replicas=0 -n $NAMESPACE
    ;;
  start-webapp1)
    kubectl scale deployment/webapp1 --replicas=1 -n $NAMESPACE
    ;;
  stop-webapp2)
    kubectl scale deployment/webapp2 --replicas=0 -n $NAMESPACE
    ;;
  start-webapp2)
    kubectl scale deployment/webapp2 --replicas=1 -n $NAMESPACE
    ;;
  stop-esb1)
    kubectl scale deployment/esb1 --replicas=0 -n $NAMESPACE
    ;;
  start-esb1)
    kubectl scale deployment/esb1 --replicas=1 -n $NAMESPACE
    ;;
  status)
    kubectl get deployments -n $NAMESPACE
    kubectl get pods -n $NAMESPACE
    ;;
  *)
    echo "用法: $0 {stop-webapp1|start-webapp1|stop-webapp2|start-webapp2|stop-esb1|start-esb1|status}"
    exit 1
    ;;
esac
```

使用方法：
```bash
chmod +x node-control.sh
./node-control.sh stop-webapp1
./node-control.sh status
./node-control.sh start-webapp1
```

