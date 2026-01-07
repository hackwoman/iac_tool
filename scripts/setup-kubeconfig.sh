#!/bin/bash
# Sealos Kubernetes 配置脚本
# 用于配置 kubectl 和 Terraform 访问 Sealos 集群

set -e

KUBECONFIG_DIR="$HOME/.kube"
KUBECONFIG_FILE="$KUBECONFIG_DIR/config"

echo "=========================================="
echo "Sealos Kubernetes 配置向导"
echo "=========================================="
echo ""

# 创建 .kube 目录
mkdir -p "$KUBECONFIG_DIR"
chmod 700 "$KUBECONFIG_DIR"

# 检查是否已有配置
if [ -f "$KUBECONFIG_FILE" ] && [ -s "$KUBECONFIG_FILE" ]; then
    echo "检测到现有 kubeconfig 文件"
    read -p "是否要覆盖现有配置? (y/N): " overwrite
    if [[ ! "$overwrite" =~ ^[Yy]$ ]]; then
        echo "保留现有配置"
        exit 0
    fi
fi

echo ""
echo "请选择配置方式:"
echo "1) 从 Sealos 控制台下载的 kubeconfig 文件"
echo "2) 手动粘贴 kubeconfig 内容"
echo "3) 使用环境变量中的 kubeconfig"
echo "4) 跳过配置（稍后手动配置）"
echo ""
read -p "请选择 (1-4): " choice

case $choice in
    1)
        echo ""
        read -p "请输入 kubeconfig 文件路径: " kubeconfig_path
        if [ -f "$kubeconfig_path" ]; then
            cp "$kubeconfig_path" "$KUBECONFIG_FILE"
            chmod 600 "$KUBECONFIG_FILE"
            echo "✓ kubeconfig 文件已复制到 $KUBECONFIG_FILE"
        else
            echo "✗ 错误: 文件不存在: $kubeconfig_path"
            exit 1
        fi
        ;;
    2)
        echo ""
        echo "请粘贴您的 kubeconfig 内容（输入完成后按 Ctrl+D）:"
        cat > "$KUBECONFIG_FILE"
        chmod 600 "$KUBECONFIG_FILE"
        echo "✓ kubeconfig 内容已保存到 $KUBECONFIG_FILE"
        ;;
    3)
        if [ -n "$KUBECONFIG" ]; then
            if [ -f "$KUBECONFIG" ]; then
                cp "$KUBECONFIG" "$KUBECONFIG_FILE"
                chmod 600 "$KUBECONFIG_FILE"
                echo "✓ 从环境变量复制 kubeconfig 到 $KUBECONFIG_FILE"
            else
                echo "$KUBECONFIG" > "$KUBECONFIG_FILE"
                chmod 600 "$KUBECONFIG_FILE"
                echo "✓ 从环境变量保存 kubeconfig 到 $KUBECONFIG_FILE"
            fi
        else
            echo "✗ 错误: KUBECONFIG 环境变量未设置"
            exit 1
        fi
        ;;
    4)
        echo "跳过配置，您可以稍后手动配置"
        exit 0
        ;;
    *)
        echo "✗ 无效选择"
        exit 1
        ;;
esac

# 验证配置
echo ""
echo "验证 Kubernetes 连接..."

# 获取当前上下文和命名空间
CURRENT_CONTEXT=$(kubectl config current-context 2>/dev/null)
CURRENT_NS=$(kubectl config view --minify -o jsonpath='{..namespace}' 2>/dev/null || echo "default")

# 尝试在命名空间级别验证（适合 Sealos 权限模型）
if kubectl auth can-i get pods --namespace="${CURRENT_NS}" &>/dev/null || \
   kubectl get pods --namespace="${CURRENT_NS}" &>/dev/null 2>&1 | grep -q -E "(NAME|Running|Pending|Succeeded|Failed)"; then
    echo "✓ Kubernetes 连接成功！"
    echo ""
    echo "当前上下文: ${CURRENT_CONTEXT}"
    echo "当前命名空间: ${CURRENT_NS}"
    echo ""
    echo "权限验证:"
    if kubectl auth can-i get pods --namespace="${CURRENT_NS}" &>/dev/null; then
        echo "  ✓ 可以在命名空间 ${CURRENT_NS} 中操作资源"
    fi
    echo ""
    echo "命名空间中的资源:"
    POD_COUNT=$(kubectl get pods --namespace="${CURRENT_NS}" --no-headers 2>/dev/null | wc -l)
    echo "  - Pods: ${POD_COUNT}"
    echo ""
    echo "✅ 配置完成！现在可以使用 Terraform 管理 Sealos 资源了。"
    echo ""
    echo "提示: 在 terraform.tfvars 中设置 namespace = \"${CURRENT_NS}\""
elif kubectl cluster-info &>/dev/null 2>&1; then
    # 如果 cluster-info 可用，使用原来的验证方式
    echo "✓ Kubernetes 连接成功！"
    echo ""
    echo "当前上下文: ${CURRENT_CONTEXT}"
    kubectl cluster-info | head -2
    echo ""
    echo "配置完成！现在可以使用 Terraform 管理 Sealos 资源了。"
else
    echo "⚠️  警告: 无法完全验证 Kubernetes 连接"
    echo "当前上下文: ${CURRENT_CONTEXT}"
    echo "当前命名空间: ${CURRENT_NS}"
    echo ""
    echo "这可能是因为权限限制（这是正常的，Sealos 用户通常只有命名空间级别权限）"
    echo "请手动验证: kubectl get pods -n ${CURRENT_NS}"
    echo ""
    read -p "是否继续? (y/N): " continue_anyway
    if [[ ! "$continue_anyway" =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

