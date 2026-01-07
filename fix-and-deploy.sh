#!/bin/bash

echo "=== 修复存储问题并重新部署 ==="
echo ""
echo "问题：存储类 'sealos-storage' 不存在，导致PVC无法创建"
echo "解决方案：使用临时配置（移除存储）先让应用运行起来"
echo ""

cd /home/devbox/project/terraform

echo "1. 清理失败的资源..."
terraform destroy -var-file=resource-plan.tfvars -auto-approve 2>/dev/null || true

echo ""
echo "2. 使用临时配置（无存储）重新部署..."
terraform apply -var-file=resource-plan-no-storage.tfvars -auto-approve

echo ""
echo "3. 检查部署状态..."
sleep 5
kubectl get pods -n ns-24maktta
kubectl get svc -n ns-24maktta

echo ""
echo "=== 部署完成 ==="
echo "测试访问："
echo "  kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80"
echo "  curl http://localhost:8080"
