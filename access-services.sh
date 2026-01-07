#!/bin/bash

echo "=== 访问服务指南 ==="
echo ""
echo "所有服务已就绪！"
echo ""
echo "选择要访问的服务："
echo "1. WebApp (通过负载均衡器) - 端口 8080"
echo "2. ESB - 端口 9091 (避免与Prometheus的9090冲突)"
echo "3. WebApp1 (直接访问) - 端口 8081"
echo "4. WebApp2 (直接访问) - 端口 8082"
echo "5. 测试所有服务"
echo ""
read -p "请选择 (1-5): " choice

case $choice in
    1)
        echo "启动 port-forward 到 nginx-lb-service:80 -> localhost:8080"
        echo "在另一个终端运行: curl http://localhost:8080"
        kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
        ;;
    2)
        echo "启动 port-forward 到 esb1-svc:9090 -> localhost:9091"
        echo "在另一个终端运行: curl http://localhost:9091"
        kubectl port-forward -n ns-24maktta svc/esb1-svc 9091:9090
        ;;
    3)
        echo "启动 port-forward 到 webapp1-svc:8080 -> localhost:8081"
        echo "在另一个终端运行: curl http://localhost:8081"
        kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
        ;;
    4)
        echo "启动 port-forward 到 webapp2-svc:8080 -> localhost:8082"
        echo "在另一个终端运行: curl http://localhost:8082"
        kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
        ;;
    5)
        echo "=== 测试所有服务 ==="
        echo ""
        echo "1. 测试WebApp负载均衡器..."
        kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 &
        PF1=$!
        sleep 3
        echo "响应:"
        curl -s http://localhost:8080 | head -5
        kill $PF1 2>/dev/null
        echo ""
        
        echo "2. 测试ESB..."
        kubectl port-forward -n ns-24maktta svc/esb1-svc 9091:9090 &
        PF2=$!
        sleep 3
        echo "响应:"
        curl -s http://localhost:9091 | head -5
        kill $PF2 2>/dev/null
        echo ""
        
        echo "3. 测试WebApp1..."
        kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080 &
        PF3=$!
        sleep 3
        echo "响应:"
        curl -s http://localhost:8081 | head -5
        kill $PF3 2>/dev/null
        echo ""
        
        echo "4. 测试WebApp2..."
        kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080 &
        PF4=$!
        sleep 3
        echo "响应:"
        curl -s http://localhost:8082 | head -5
        kill $PF4 2>/dev/null
        echo ""
        echo "测试完成！"
        ;;
    *)
        echo "无效选择"
        exit 1
        ;;
esac
