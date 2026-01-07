#!/bin/bash
# Prometheus访问测试脚本

echo "=== Prometheus 访问诊断 ==="
echo ""

# 检查port-forward
echo "1. 检查Port-forward..."
PF_PID=$(ps aux | grep "kubectl port-forward.*prometheus" | grep -v grep | awk '{print $2}')
if [ -n "$PF_PID" ]; then
    echo "   ✅ Port-forward运行中 (PID: $PF_PID)"
else
    echo "   ❌ Port-forward未运行"
    echo "   正在启动..."
    kubectl port-forward -n ns-24maktta svc/prometheus-service 9090:9090 > /dev/null 2>&1 &
    sleep 2
    echo "   ✅ Port-forward已启动"
fi

# 检查端口
echo "2. 检查端口监听..."
if netstat -tlnp 2>/dev/null | grep -q ":9090" || ss -tlnp 2>/dev/null | grep -q ":9090"; then
    echo "   ✅ 端口9090正在监听"
else
    echo "   ❌ 端口9090未监听"
fi

# 测试健康检查
echo "3. 测试健康检查..."
HEALTH=$(curl -s http://localhost:9090/-/healthy 2>/dev/null)
if [ "$HEALTH" = "Prometheus Server is Healthy." ]; then
    echo "   ✅ 健康检查通过"
else
    echo "   ❌ 健康检查失败: $HEALTH"
fi

# 测试主页面
echo "4. 测试主页面..."
STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:9090 2>/dev/null)
if [ "$STATUS" = "200" ] || [ "$STATUS" = "302" ]; then
    echo "   ✅ 主页面可访问 (HTTP $STATUS)"
else
    echo "   ❌ 主页面访问失败 (HTTP $STATUS)"
fi

# 测试graph页面
echo "5. 测试Graph页面..."
GRAPH_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:9090/graph 2>/dev/null)
if [ "$GRAPH_STATUS" = "200" ]; then
    echo "   ✅ Graph页面可访问 (HTTP $GRAPH_STATUS)"
else
    echo "   ❌ Graph页面访问失败 (HTTP $GRAPH_STATUS)"
fi

echo ""
echo "=== 访问信息 ==="
echo "浏览器访问地址:"
echo "  http://localhost:9090"
echo "  http://127.0.0.1:9090"
echo ""
echo "如果浏览器还是没反应，尝试："
echo "  1. 强制刷新: Ctrl+F5 (Windows/Linux) 或 Cmd+Shift+R (Mac)"
echo "  2. 打开无痕/隐私模式"
echo "  3. 检查浏览器控制台 (F12) 是否有错误"
echo "  4. 等待10-15秒让页面完全加载"
echo "  5. 尝试直接访问: http://localhost:9090/graph"
echo ""

