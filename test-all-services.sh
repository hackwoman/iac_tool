#!/bin/bash

echo "=== 测试所有服务 ==="
echo ""

echo "1. 测试WebApp1 (直接访问)..."
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080 &
PF1=$!
sleep 3
curl -s http://localhost:8081 | head -3
kill $PF1 2>/dev/null
echo ""

echo "2. 测试WebApp2 (直接访问)..."
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080 &
PF2=$!
sleep 3
curl -s http://localhost:8082 | head -3
kill $PF2 2>/dev/null
echo ""

echo "3. 测试ESB..."
kubectl port-forward -n ns-24maktta svc/esb1-svc 9091:9090 &
PF3=$!
sleep 3
curl -s http://localhost:9091 | head -3
kill $PF3 2>/dev/null
echo ""

echo "4. 测试Nginx负载均衡器..."
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 &
PF4=$!
sleep 3
echo "访问 http://localhost:8080 (保持运行，按Ctrl+C停止)"
echo "响应:"
curl -s http://localhost:8080 | head -5
echo ""
echo "Port-forward正在运行，可以在浏览器访问 http://localhost:8080"
echo "按Ctrl+C停止port-forward"
wait $PF4
