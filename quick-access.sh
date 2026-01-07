#!/bin/bash

echo "=== 快速访问服务 ==="
echo ""
echo "选择要访问的服务:"
echo "1. WebApp1 (紫色主题) - 端口 8081"
echo "2. WebApp2 (粉色主题) - 端口 8082"
echo "3. ESB1 (黄粉渐变主题) - 端口 9091 (避免与Prometheus冲突)"
echo "4. Nginx负载均衡器 (随机分发) - 端口 8080"
echo "5. 启动所有服务的port-forward"
echo ""
read -p "请选择 (1-5): " choice

case $choice in
    1)
        echo "启动 WebApp1 port-forward..."
        kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
        ;;
    2)
        echo "启动 WebApp2 port-forward..."
        kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
        ;;
    3)
        echo "启动 ESB1 port-forward..."
        kubectl port-forward -n ns-24maktta svc/esb1-svc 9091:9090
        ;;
    4)
        echo "启动 Nginx负载均衡器 port-forward..."
        echo "提示: 多次刷新可以看到不同的节点（webapp1或webapp2）"
        kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
        ;;
    5)
        echo "启动所有服务的port-forward（在后台）..."
        kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080 > /tmp/pf-webapp1.log 2>&1 &
        kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080 > /tmp/pf-webapp2.log 2>&1 &
        kubectl port-forward -n ns-24maktta svc/esb1-svc 9091:9090 > /tmp/pf-esb1.log 2>&1 &
        kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80 > /tmp/pf-lb.log 2>&1 &
        sleep 2
        echo ""
        echo "所有服务已启动！"
        echo ""
        echo "访问地址:"
        echo "  WebApp1:  http://localhost:8081"
        echo "  WebApp2:  http://localhost:8082"
        echo "  ESB1:     http://localhost:9091"
        echo "  负载均衡: http://localhost:8080"
        echo ""
        echo "测试访问:"
        echo "  curl http://localhost:8081"
        echo "  curl http://localhost:8082"
        echo "  curl http://localhost:9091"
        echo "  curl http://localhost:8080"
        echo ""
        echo "停止所有port-forward: pkill -f 'kubectl port-forward'"
        ;;
    *)
        echo "无效选择"
        exit 1
        ;;
esac
