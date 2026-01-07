#!/bin/bash
# 快速访问 localhost:8080 的脚本

echo "启动 port-forward 到 nginx-lb-service:80 -> localhost:8080"
echo ""

# 停止现有的port-forward
pkill -f "kubectl port-forward.*8080" 2>/dev/null
sleep 1

# 启动新的port-forward
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80

# 注意：这个脚本会阻塞，直到按Ctrl+C停止
