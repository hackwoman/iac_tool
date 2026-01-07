#!/bin/bash
# Prometheus访问脚本

NAMESPACE="ns-24maktta"
SERVICE="prometheus-service"
PORT="9090"

echo "=== Prometheus 访问设置 ==="
echo ""

# 检查Pod状态
echo "1. 检查Prometheus Pod状态..."
POD_STATUS=$(kubectl get pods -n $NAMESPACE -l app=prometheus -o jsonpath='{.items[0].status.phase}' 2>/dev/null)
if [ "$POD_STATUS" = "Running" ]; then
    echo "   ✅ Prometheus Pod 运行中"
else
    echo "   ❌ Prometheus Pod 状态: $POD_STATUS"
    exit 1
fi

# 检查Service
echo "2. 检查Prometheus Service..."
SVC_EXISTS=$(kubectl get svc -n $NAMESPACE $SERVICE 2>/dev/null | wc -l)
if [ "$SVC_EXISTS" -gt 0 ]; then
    echo "   ✅ Service 存在"
else
    echo "   ❌ Service 不存在"
    exit 1
fi

# 检查port-forward是否已运行
echo "3. 检查Port-forward..."
PF_PID=$(ps aux | grep "kubectl port-forward.*$SERVICE" | grep -v grep | awk '{print $2}')
if [ -n "$PF_PID" ]; then
    echo "   ✅ Port-forward 已在运行 (PID: $PF_PID)"
    echo "   正在停止旧的port-forward..."
    kill $PF_PID 2>/dev/null
    sleep 1
fi

# 启动port-forward
echo "4. 启动Port-forward..."
kubectl port-forward -n $NAMESPACE svc/$SERVICE $PORT:9090 > /dev/null 2>&1 &
PF_PID=$!
sleep 2

# 检查port-forward是否成功
if ps -p $PF_PID > /dev/null; then
    echo "   ✅ Port-forward 已启动 (PID: $PF_PID)"
else
    echo "   ❌ Port-forward 启动失败"
    exit 1
fi

# 测试连接
echo "5. 测试连接..."
HEALTH=$(curl -s http://localhost:$PORT/-/healthy 2>/dev/null)
if [ "$HEALTH" = "Prometheus Server is Healthy." ]; then
    echo "   ✅ Prometheus 健康检查通过"
else
    echo "   ⚠️  健康检查未通过，但可能仍在启动中"
fi

echo ""
echo "=== 访问信息 ==="
echo "浏览器访问: http://localhost:$PORT"
echo ""
echo "常用查询示例:"
echo "  - 查看所有指标: http://localhost:$PORT/api/v1/label/__name__/values"
echo "  - 查询CPU使用率: rate(container_cpu_usage_seconds_total[5m])"
echo "  - 查询内存使用: container_memory_usage_bytes"
echo ""
echo "停止Port-forward:"
echo "  kill $PF_PID"
echo "  或"
echo "  pkill -f 'port-forward.*$SERVICE'"
echo ""

