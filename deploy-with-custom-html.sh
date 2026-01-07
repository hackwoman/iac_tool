#!/bin/bash

echo "=== 部署带自定义HTML主页的应用 ==="
echo ""

cd /home/devbox/project/terraform

echo "1. 清理现有资源..."
terraform destroy -var-file=resource-plan-no-storage.tfvars -auto-approve 2>/dev/null || true

echo ""
echo "2. 使用自定义HTML配置重新部署..."
terraform apply -var-file=resource-plan-with-html.tfvars -auto-approve

echo ""
echo "3. 等待Pod就绪..."
sleep 10
kubectl get pods -n ns-24maktta

echo ""
echo "=== 部署完成 ==="
echo ""
echo "测试访问："
echo "1. WebApp1 (紫色主题):"
echo "   kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080"
echo "   访问: http://localhost:8081"
echo ""
echo "2. WebApp2 (粉色主题):"
echo "   kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080"
echo "   访问: http://localhost:8082"
echo ""
echo "3. ESB1 (黄粉渐变主题):"
echo "   kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090"
echo "   访问: http://localhost:9090"
echo ""
echo "4. 通过负载均衡器访问（会随机分发到webapp1或webapp2）:"
echo "   kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80"
echo "   访问: http://localhost:8080 (多次刷新可以看到不同的节点)"
