# 负载均衡测试指南

## ✅ 已完成配置

两个WebApp节点现在有**明显不同的主页**，便于测试负载均衡：

### WebApp Node 1
- **颜色**: 紫色渐变背景 (#667eea → #764ba2)
- **图标**: 🚀
- **标题**: "WebApp Node 1"
- **节点编号**: 1

### WebApp Node 2
- **颜色**: 粉色渐变背景 (#f093fb → #f5576c)
- **图标**: 🎯
- **标题**: "WebApp Node 2"
- **节点编号**: 2

## 测试方法

### 方法1: 使用测试脚本（推荐）

```bash
cd /home/devbox/project
./test-load-balancer.sh
```

### 方法2: 浏览器测试（最直观）

```bash
# 1. 启动port-forward
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 2. 在浏览器打开: http://localhost:8080

# 3. 多次刷新页面（F5或Ctrl+R）
#    应该看到：
#    - 紫色页面 = WebApp Node 1
#    - 粉色页面 = WebApp Node 2
```

### 方法3: 命令行测试

```bash
# 启动port-forward（后台）
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 &

# 发送多个请求
for i in {1..20}; do
  echo "请求 $i:"
  curl -s http://localhost:8080 | grep -oE "WebApp Node [12]|节点编号: [12]"
  sleep 0.5
done
```

### 方法4: 直接访问各个节点（对比）

```bash
# 访问节点1（应该总是紫色）
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
# 浏览器: http://localhost:8081 (紫色)

# 访问节点2（应该总是粉色）
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
# 浏览器: http://localhost:8082 (粉色)

# 通过负载均衡器（应该随机显示紫色或粉色）
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
# 浏览器: http://localhost:8080 (随机)
```

## 验证负载均衡是否生效

### 成功标志

✅ **负载均衡正常工作**的表现：
- 多次刷新浏览器，页面颜色在**紫色**和**粉色**之间变化
- 命令行测试中，看到 "WebApp Node 1" 和 "WebApp Node 2" 交替出现
- 两个节点都有请求分发

### 如果只看到一个节点

可能的原因：
1. **连接复用**: HTTP keep-alive可能导致同一连接总是路由到同一节点
   - **解决**: 在浏览器中禁用缓存，或使用无痕模式
   - **解决**: 增加请求间隔时间

2. **负载均衡算法**: 当前使用轮询算法，应该会均匀分发
   - 如果还是只看到一个节点，可能需要更多请求

3. **Pod未就绪**: 检查两个Pod是否都在运行
   ```bash
   kubectl get pods -n ns-24maktta | grep webapp
   ```

## 快速验证命令

```bash
# 检查Pod状态
kubectl get pods -n ns-24maktta -l app=webapp1
kubectl get pods -n ns-24maktta -l app=webapp2

# 检查ConfigMap（HTML内容）
kubectl get configmap -n ns-24maktta | grep html
kubectl describe configmap webapp1-html -n ns-24maktta
kubectl describe configmap webapp2-html -n ns-24maktta

# 检查nginx配置
kubectl exec -n ns-24maktta $(kubectl get pod -n ns-24maktta -l app=nginx-lb -o jsonpath='{.items[0].metadata.name}') -- cat /etc/nginx/conf.d/nginx.conf

# 测试各个节点
curl http://localhost:8081  # 应该显示紫色（节点1）
curl http://localhost:8082  # 应该显示粉色（节点2）
curl http://localhost:8080  # 应该随机显示紫色或粉色
```

## 预期结果

通过负载均衡器访问时：
- **第1次请求**: 可能显示紫色（节点1）或粉色（节点2）
- **第2次请求**: 应该显示另一个颜色
- **第3次请求**: 又切换回来
- **持续刷新**: 两种颜色交替出现

这说明nginx负载均衡器正在**轮询分发**请求到两个后端节点。

## 故障排查

### 问题：总是看到同一个节点

**解决方案**:
1. 清除浏览器缓存
2. 使用无痕/隐私模式
3. 增加请求间隔
4. 检查nginx配置是否正确

### 问题：看不到HTML内容

**检查**:
```bash
# 检查ConfigMap是否存在
kubectl get configmap -n ns-24maktta webapp1-html webapp2-html

# 检查Pod是否挂载了ConfigMap
kubectl describe pod <pod-name> -n ns-24maktta | grep -A 5 "Mounts"

# 检查Pod内的文件
kubectl exec -n ns-24maktta <pod-name> -- ls -la /usr/share/nginx/html/
kubectl exec -n ns-24maktta <pod-name> -- cat /usr/share/nginx/html/index.html | head -5
```

## 总结

现在两个WebApp节点有**明显不同的视觉标识**：
- 🚀 **紫色** = WebApp Node 1
- 🎯 **粉色** = WebApp Node 2

通过负载均衡器访问时，多次刷新应该能看到两种颜色交替出现，这证明负载均衡正常工作！

