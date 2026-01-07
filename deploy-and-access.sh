#!/bin/bash

echo "=== 部署应用并访问 ==="
echo ""

cd /home/devbox/project/terraform

# 检查是否已初始化
if [ ! -d ".terraform" ]; then
    echo "初始化Terraform..."
    terraform init
fi

echo ""
echo "选择部署配置:"
echo "1. 基础配置（无存储，无自定义HTML）"
echo "2. 带自定义HTML的配置（推荐，便于区分节点）"
echo ""
read -p "请选择 (1-2): " config_choice

case $config_choice in
    1)
        CONFIG_FILE="resource-plan-no-storage.tfvars"
        ;;
    2)
        CONFIG_FILE="resource-plan-with-html.tfvars"
        ;;
    *)
        echo "无效选择，使用默认配置"
        CONFIG_FILE="resource-plan-no-storage.tfvars"
        ;;
esac

echo ""
echo "使用配置: $CONFIG_FILE"
echo "开始部署..."
echo ""

terraform apply -var-file=$CONFIG_FILE -auto-approve

if [ $? -eq 0 ]; then
    echo ""
    echo "=== 部署成功！ ==="
    echo ""
    echo "等待Pod就绪..."
    sleep 10
    
    echo ""
    echo "当前Pod状态:"
    kubectl get pods -n ns-24maktta | grep -E "webapp|esb|nginx-lb"
    
    echo ""
    echo "=== 现在可以访问服务了 ==="
    echo ""
    echo "运行以下命令启动port-forward:"
    echo "  ./quick-access.sh"
    echo ""
    echo "或直接访问:"
    echo "  kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80"
    echo "  然后在浏览器打开: http://localhost:8080"
else
    echo ""
    echo "部署失败，请检查错误信息"
    exit 1
fi
