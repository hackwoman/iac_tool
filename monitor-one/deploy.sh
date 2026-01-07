#!/bin/bash
# Monitor-ONE 部署脚本

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TERRAFORM_DIR="${SCRIPT_DIR}/terraform"

echo "=== Monitor-ONE 监控平台部署 ==="
echo ""

# 检查terraform是否安装
if ! command -v terraform &> /dev/null; then
    echo "错误: terraform 未安装"
    exit 1
fi

# 检查kubectl是否安装
if ! command -v kubectl &> /dev/null; then
    echo "错误: kubectl 未安装"
    exit 1
fi

# 进入terraform目录
cd "${TERRAFORM_DIR}"

# 检查配置文件
TFVARS_FILE="monitor-plan.tfvars"
if [ ! -f "${TFVARS_FILE}" ]; then
    echo "错误: 配置文件 ${TFVARS_FILE} 不存在"
    echo "请先创建并配置 ${TFVARS_FILE}"
    exit 1
fi

echo "1. 初始化Terraform..."
terraform init

echo ""
echo "2. 验证配置..."
terraform validate

echo ""
echo "3. 生成执行计划..."
terraform plan -var-file="${TFVARS_FILE}"

echo ""
read -p "是否继续部署? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "部署已取消"
    exit 0
fi

# 确保不会将输入写入文件
exec < /dev/tty

echo ""
echo "4. 开始部署..."
terraform apply -var-file="${TFVARS_FILE}" -auto-approve

echo ""
echo "=== 部署完成 ==="
echo ""
echo "访问Prometheus UI:"
echo "  kubectl port-forward -n $(grep '^namespace' ${TFVARS_FILE} | cut -d'"' -f2) svc/prometheus-service 9090:9090"
echo "  然后访问 http://localhost:9090"
echo ""
echo "查看Pod状态:"
echo "  kubectl get pods -n $(grep '^namespace' ${TFVARS_FILE} | cut -d'"' -f2)"
echo ""

