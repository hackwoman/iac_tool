#!/bin/bash

echo "=== 测试负载均衡器 ==="
echo ""
echo "启动port-forward到nginx负载均衡器..."
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 > /tmp/pf-lb.log 2>&1 &
PF_PID=$!
sleep 3

echo "测试访问（多次请求以观察负载均衡效果）..."
echo ""
echo "请求结果（显示节点编号）:"
echo "------------------------"

for i in {1..10}; do
    result=$(curl -s http://localhost:8080 2>/dev/null | grep -o "节点编号: [12]" | head -1)
    if [ -z "$result" ]; then
        result="无法识别"
    fi
    echo "请求 $i: $result"
    sleep 0.5
done

echo ""
echo "------------------------"
echo ""
echo "✅ 测试完成！"
echo ""
echo "如果看到'节点编号: 1'和'节点编号: 2'交替出现，说明负载均衡正常工作！"
echo ""
echo "停止port-forward: kill $PF_PID"
echo "或访问浏览器: http://localhost:8080 (多次刷新可以看到不同的节点)"
