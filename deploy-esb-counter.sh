#!/bin/bash

echo "=== 部署ESB计数服务和WebApp集成 ==="
echo ""

cd /home/devbox/project/terraform

echo "1. 应用配置更新..."
terraform apply -var-file=resource-plan-no-storage.tfvars -auto-approve

echo ""
echo "2. 等待Pod就绪..."
sleep 15

echo ""
echo "3. 检查Pod状态..."
kubectl get pods -n ns-24maktta | grep -E "webapp|esb"

echo ""
echo "=== 部署完成 ==="
echo ""
echo "测试方法:"
echo "1. 访问WebApp（会自动调用ESB）:"
echo "   kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080"
echo "   浏览器: http://localhost:8081"
echo ""
echo "2. 直接访问ESB API:"
echo "   kubectl port-forward -n ns-24maktta svc/esb1-svc 9090:9090"
echo "   curl http://localhost:9090/api/stats"
echo ""
echo "3. 测试负载均衡（两个WebApp都会调用ESB）:"
echo "   kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80"
echo "   浏览器: http://localhost:8080 (多次刷新)"
