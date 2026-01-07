# ESB访问计数服务集成指南

## ✅ 已实现功能

1. **ESB计数服务**: Node.js服务，提供访问计数统计API
2. **WebApp集成**: WebApp页面自动调用ESB服务，显示访问统计
3. **架构访问构造**: 实现了WebApp → ESB的微服务调用

## 架构访问流程

```
用户访问WebApp
    ↓
WebApp页面加载 (index.html)
    ↓
JavaScript自动执行 callESB()
    ↓
发送 POST 请求到 esb1-svc:9090/api/counter
    ↓
ESB服务增加计数 (计数器 +1)
    ↓
发送 GET 请求到 esb1-svc:9090/api/stats
    ↓
ESB服务返回统计信息
    ↓
WebApp页面显示: "第 X 次访问ESB服务！总访问次数: X"
```

## 快速测试

### 方法1: 访问WebApp（自动调用ESB）

```bash
# 启动WebApp1
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080

# 浏览器访问: http://localhost:8081
# 页面会自动调用ESB服务，显示访问统计
```

### 方法2: 通过负载均衡器访问

```bash
# 启动负载均衡器
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 浏览器访问: http://localhost:8080
# 多次刷新应该看到：
# - 不同的WebApp节点（紫色/粉色交替）
# - 每次刷新ESB计数都会增加
```

### 方法3: 直接测试ESB API

```bash
# 启动ESB服务
kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090

# 测试API
curl -X POST http://localhost:9090/api/counter
curl http://localhost:9090/api/stats
```

## ESB API文档

### POST /api/counter
增加访问计数

**请求**:
```bash
curl -X POST http://esb1-svc:9090/api/counter
```

**响应**:
```json
{
  "success": true,
  "count": 5,
  "message": "访问计数已更新: 5"
}
```

### GET /api/counter
获取当前计数（不增加）

**请求**:
```bash
curl http://esb1-svc:9090/api/counter
```

**响应**:
```json
{
  "success": true,
  "count": 5,
  "message": "当前访问计数: 5"
}
```

### GET /api/stats
获取统计信息

**请求**:
```bash
curl http://esb1-svc:9090/api/stats
```

**响应**:
```json
{
  "success": true,
  "totalVisits": 5,
  "service": "ESB Node 1",
  "timestamp": "2025-12-28T04:20:00.000Z"
}
```

## WebApp页面功能

### 自动功能
- ✅ 页面加载时自动调用ESB服务
- ✅ 每30秒自动刷新统计
- ✅ 显示当前访问次数
- ✅ 显示总访问次数

### 手动功能
- ✅ 点击"刷新统计"按钮手动更新

### 显示内容
- **ESB访问统计**区域显示：
  - 大号数字：`第 X 次`
  - 详细信息：`✅ 成功访问ESB服务！总访问次数: X`

## 测试场景

### 场景1: 验证WebApp调用ESB

```bash
# 1. 启动WebApp
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080

# 2. 在浏览器打开: http://localhost:8081
# 3. 观察ESB访问统计区域
# 4. 多次刷新页面，计数应该增加
```

### 场景2: 验证负载均衡 + ESB调用

```bash
# 1. 启动负载均衡器
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 2. 在浏览器打开: http://localhost:8080
# 3. 多次刷新，应该看到：
#    - 页面颜色在紫色和粉色之间变化（不同WebApp节点）
#    - ESB计数每次都在增加
```

### 场景3: 验证两个WebApp都调用ESB

```bash
# 访问WebApp1
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
# 浏览器: http://localhost:8081，记录计数

# 访问WebApp2
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
# 浏览器: http://localhost:8082，计数应该继续增加
```

## 故障排查

### 问题: WebApp无法连接ESB

**检查**:
```bash
# 1. 检查ESB Pod是否运行
kubectl get pods -n ns-24maktta -l app=esb1

# 2. 检查ESB服务
kubectl get svc -n ns-24maktta esb1-svc

# 3. 从WebApp Pod测试ESB连接
kubectl exec -n ns-24maktta <webapp-pod> -- curl -s http://esb1-svc:9090/api/stats

# 4. 检查ESB日志
kubectl logs -n ns-24maktta -l app=esb1
```

### 问题: 计数不增加

**可能原因**:
1. ESB Pod重启（计数器存储在/tmp，重启会重置）
2. 浏览器缓存导致JavaScript未执行
3. CORS问题

**解决**:
- 清除浏览器缓存
- 使用无痕模式
- 检查浏览器控制台错误信息

## 架构优势

1. **服务解耦**: WebApp和ESB独立部署和扩展
2. **可观测性**: 通过计数统计观察服务调用
3. **微服务架构**: 符合微服务设计原则
4. **负载均衡**: WebApp层有负载均衡，ESB层独立服务

## 下一步优化建议

1. **持久化存储**: 使用数据库或Redis存储计数（当前使用临时文件）
2. **监控告警**: 添加Prometheus监控指标
3. **服务网格**: 使用Istio等实现更高级的服务治理
4. **API网关**: 添加API网关统一管理API

