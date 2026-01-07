#!/bin/bash

echo "=== 负载均衡测试脚本（改进版）==="
echo ""

# 停止现有的port-forward
pkill -f "kubectl port-forward.*8080" 2>/dev/null
sleep 2

# 启动port-forward
echo "启动port-forward..."
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 > /tmp/pf-lb-test.log 2>&1 &
PF_PID=$!
sleep 4

echo "发送30个请求，观察节点分发..."
echo "----------------------------------------"

node1_count=0
node2_count=0
results=()

for i in {1..30}; do
    # 使用HTTP/1.0并禁用keepalive
    result=$(curl -s --http1.0 --no-keepalive http://localhost:8080 2>/dev/null | grep -oE "WebApp Node [12]" | head -1)
    
    if [ "$result" = "WebApp Node 1" ]; then
        node1_count=$((node1_count + 1))
        results+=("1")
        printf "请求 %2d: %s ✅\n" $i "$result"
    elif [ "$result" = "WebApp Node 2" ]; then
        node2_count=$((node2_count + 1))
        results+=("2")
        printf "请求 %2d: %s ✅\n" $i "$result"
    else
        results+=("?")
        printf "请求 %2d: 无法识别 ❌\n" $i
    fi
    sleep 0.1
done

echo "----------------------------------------"
echo ""
echo "📊 统计结果:"
echo "   节点1: $node1_count 次 ($((node1_count * 100 / 30))%)"
echo "   节点2: $node2_count 次 ($((node2_count * 100 / 30))%)"
echo ""
echo "请求序列: ${results[*]}"
echo ""

if [ "$node1_count" -gt 0 ] && [ "$node2_count" -gt 0 ]; then
    echo "✅ 负载均衡正常工作！两个节点都有请求分发"
    echo ""
    echo "💡 提示:"
    echo "   - 在浏览器访问 http://localhost:8080"
    echo "   - 使用无痕模式或禁用缓存"
    echo "   - 多次刷新应该能看到紫色（节点1）和粉色（节点2）交替出现"
else
    echo "⚠️  仍然只看到一个节点"
    echo ""
    echo "可能的原因:"
    echo "  1. HTTP连接复用（浏览器缓存）"
    echo "  2. 建议在浏览器无痕模式下测试"
    echo "  3. 或使用多个不同的客户端IP测试"
fi

echo ""
echo "停止port-forward: kill $PF_PID"
