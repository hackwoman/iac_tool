#!/bin/bash

echo "=== 测试WebApp访问（通过负载均衡器） ==="
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 &
PF_PID=$!
sleep 3
echo "访问 http://localhost:8080"
curl -s http://localhost:8080 | head -10
kill $PF_PID 2>/dev/null
wait $PF_PID 2>/dev/null

echo -e "\n=== 测试ESB访问 ==="
kubectl port-forward -n ns-24maktta svc/esb1-svc 9091:9090 &
PF_PID=$!
sleep 3
echo "访问 http://localhost:9091"
curl -s http://localhost:9091 | head -10
kill $PF_PID 2>/dev/null
wait $PF_PID 2>/dev/null

echo -e "\n测试完成！"
