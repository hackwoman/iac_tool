# 负载均衡测试问题解决方案

## 问题现象

通过 `kubectl port-forward` 测试时，只看到节点1，看不到节点2。

## 根本原因

**HTTP连接复用**：`kubectl port-forward` 会复用TCP连接，nginx认为所有请求来自同一个客户端，可能总是路由到同一个后端节点。

## 解决方案

### ✅ 方案1: 从Nginx Pod内部测试（最准确）

这是最准确的测试方法，避免了port-forward的连接复用问题：

```bash
cd /home/devbox/project
./test-lb-from-nginx.sh
```

或者手动测试：

```bash
NGINX_POD=$(kubectl get pod -n ns-24maktta -l app=nginx-lb -o jsonpath='{.items[0].metadata.name}')

# 发送多个请求
for i in {1..10}; do
  kubectl exec -n ns-24maktta $NGINX_POD -- curl -s http://localhost/ | grep "WebApp Node"
  sleep 0.2
done
```

**预期结果**: 应该看到节点1和节点2交替出现 ✅

### ✅ 方案2: 浏览器测试（推荐用于实际验证）

1. **启动port-forward**:
   ```bash
   kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
   ```

2. **在浏览器中访问**:
   - 打开: http://localhost:8080
   - **使用无痕/隐私模式**（重要！）
   - **禁用缓存**（F12 -> Network -> 勾选 "Disable cache"）
   - **多次刷新页面**（F5或Ctrl+R）

3. **观察结果**:
   - 应该看到**紫色页面**（节点1）和**粉色页面**（节点2）交替出现
   - 如果只看到一种颜色，尝试：
     - 清除浏览器缓存
     - 使用不同的浏览器
     - 增加刷新间隔

### ✅ 方案3: 使用多个不同的客户端

```bash
# 终端1
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 终端2
curl http://localhost:8080 | grep "WebApp Node"

# 终端3
curl http://localhost:8080 | grep "WebApp Node"

# 每个终端应该可能看到不同的节点
```

### ✅ 方案4: 直接访问各个节点（对比测试）

```bash
# 访问节点1（应该总是紫色）
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
# 浏览器: http://localhost:8081

# 访问节点2（应该总是粉色）
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
# 浏览器: http://localhost:8082

# 通过负载均衡器（应该随机）
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
# 浏览器: http://localhost:8080
```

## 已验证的配置

✅ **Nginx配置正确**:
- 使用轮询算法（round-robin）
- 两个后端服务都配置正确
- 从nginx pod内部测试证明负载均衡正常工作

✅ **两个节点都正常**:
- WebApp1: 紫色主题，节点编号1
- WebApp2: 粉色主题，节点编号2

## 测试结果说明

### 从Nginx Pod内部测试
- ✅ **正常工作**: 节点1和节点2交替出现
- ✅ **证明**: 负载均衡配置正确

### 通过Port-Forward测试
- ⚠️ **可能只看到节点1**: 因为连接复用
- 💡 **解决**: 使用浏览器无痕模式测试

## 最佳实践

1. **开发测试**: 使用 `test-lb-from-nginx.sh` 脚本（最准确）
2. **实际验证**: 使用浏览器无痕模式（最直观）
3. **性能测试**: 使用多个不同的客户端IP

## 快速验证命令

```bash
# 最准确的测试（从nginx内部）
cd /home/devbox/project
./test-lb-from-nginx.sh

# 浏览器测试（最直观）
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
# 然后在浏览器无痕模式访问: http://localhost:8080
```

## 总结

**负载均衡配置是正确的**，问题在于测试方法。建议：
- ✅ 使用 `test-lb-from-nginx.sh` 进行准确测试
- ✅ 使用浏览器无痕模式进行直观验证
- ✅ 两个节点的主页颜色不同（紫色vs粉色），便于区分

