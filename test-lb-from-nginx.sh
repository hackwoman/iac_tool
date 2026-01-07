#!/bin/bash

echo "=== 从Nginx Pod内部测试负载均衡 ==="
echo ""
echo "这是最准确的测试方法，因为避免了port-forward的连接复用问题"
echo ""

NGINX_POD=$(kubectl get pod -n ns-24maktta -l app=nginx-lb -o jsonpath='{.items[0].metadata.name}')

if [ -z "$NGINX_POD" ]; then
    echo "❌ 找不到nginx-lb pod"
    exit 1
fi

echo "使用Pod: $NGINX_POD"
echo ""
echo "发送20个请求，观察节点分发："
echo "----------------------------------------"

node1_count=0
node2_count=0
results=()

for i in {1..20}; do
    result=$(kubectl exec -n ns-24maktta $NGINX_POD -- curl -s http://localhost/ 2>/dev/null | grep -oE "WebApp Node [12]" | head -1)
    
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
    sleep 0.2
done

echo "----------------------------------------"
echo ""
echo "📊 统计结果:"
echo "   节点1: $node1_count 次 ($((node1_count * 100 / 20))%)"
echo "   节点2: $node2_count 次 ($((node2_count * 100 / 20))%)"
echo ""
echo "请求序列: ${results[*]}"
echo ""

if [ "$node1_count" -gt 0 ] && [ "$node2_count" -gt 0 ]; then
    echo "✅ 负载均衡正常工作！两个节点都有请求分发"
    echo ""
    echo "💡 说明:"
    echo "   - 从nginx pod内部测试证明负载均衡正常工作"
    echo "   - 如果通过port-forward只看到节点1，是因为连接复用"
    echo "   - 在浏览器中测试（无痕模式）应该能看到两个节点"
else
    echo "⚠️  仍然只看到一个节点，需要检查nginx配置"
fi
