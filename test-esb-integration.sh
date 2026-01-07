#!/bin/bash

echo "=== 测试ESB集成架构 ==="
echo ""

echo "1. 测试ESB API（从集群内部）..."
echo "----------------------------------------"
kubectl exec -n ns-24maktta $(kubectl get pod -n ns-24maktta -l app=webapp1 -o jsonpath='{.items[0].metadata.name}') -- sh -c '
  echo "获取统计:"
  curl -s http://esb1-svc:9090/api/stats | grep -o "totalVisits.*" | head -1
  echo ""
  echo "增加计数:"
  curl -s -X POST http://esb1-svc:9090/api/counter | grep -o "count.*" | head -1
  echo ""
  echo "再次获取统计:"
  curl -s http://esb1-svc:9090/api/stats | grep -o "totalVisits.*" | head -1
'

echo ""
echo "2. 测试WebApp页面（应该包含ESB调用）..."
echo "----------------------------------------"
echo "启动port-forward..."
pkill -f "kubectl port-forward.*8081" 2>/dev/null
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080 > /tmp/pf-webapp1-test.log 2>&1 &
sleep 3

echo "检查页面内容:"
curl -s http://localhost:8081 | grep -A 10 "ESB访问统计" | head -15

echo ""
echo "✅ 测试完成！"
echo ""
echo "现在可以："
echo "1. 在浏览器访问: http://localhost:8081"
echo "   应该看到ESB访问统计显示"
echo ""
echo "2. 通过负载均衡器访问:"
echo "   kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80"
echo "   浏览器: http://localhost:8080"
echo "   每次刷新都会调用ESB，计数会增加"
