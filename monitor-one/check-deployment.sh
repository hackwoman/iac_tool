#!/bin/bash

NAMESPACE="ns-24maktta"

echo "=========================================="
echo "监控组件部署状态检查"
echo "=========================================="
echo ""

echo "📦 1. Pod状态检查"
echo "----------------------------------------"
kubectl get pods -n $NAMESPACE -l app=prometheus 2>/dev/null || echo "❌ Prometheus Pod未找到"
kubectl get pods -n $NAMESPACE -l app=smartgate 2>/dev/null || echo "❌ SmartGate Pod未找到"
kubectl get pods -n $NAMESPACE -l app=kube-state-metrics 2>/dev/null || echo "❌ kube-state-metrics Pod未找到"
kubectl get pods -n $NAMESPACE -l app=node-exporter 2>/dev/null || echo "⚠️  node-exporter Pod未找到（可能已禁用）"
echo ""

echo "📋 2. 所有监控相关Pod详情"
echo "----------------------------------------"
kubectl get pods -n $NAMESPACE -o wide | grep -E "(prometheus|smartgate|kube-state|node-exporter)" || echo "未找到监控相关Pod"
echo ""

echo "🔌 3. Service状态检查"
echo "----------------------------------------"
kubectl get svc -n $NAMESPACE | grep -E "(prometheus|smartgate|kube-state|node-exporter)" || echo "未找到监控相关Service"
echo ""

echo "🚀 4. Deployment状态检查"
echo "----------------------------------------"
kubectl get deployments -n $NAMESPACE | grep -E "(prometheus|smartgate|kube-state)" || echo "未找到监控相关Deployment"
echo ""

echo "📊 5. DaemonSet状态检查（node-exporter）"
echo "----------------------------------------"
kubectl get daemonsets -n $NAMESPACE 2>/dev/null | grep -E "(node-exporter)" || echo "⚠️  node-exporter DaemonSet未找到（可能已禁用）"
echo ""

echo "🔍 6. Pod详细状态"
echo "----------------------------------------"
echo "Prometheus:"
PROM_POD=$(kubectl get pods -n $NAMESPACE -l app=prometheus -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -n "$PROM_POD" ]; then
    kubectl get pod $PROM_POD -n $NAMESPACE -o jsonpath='{.status.phase}' 2>/dev/null && echo " - $PROM_POD"
    kubectl get pod $PROM_POD -n $NAMESPACE -o jsonpath='  Ready: {.status.containerStatuses[0].ready}' 2>/dev/null && echo ""
else
    echo "❌ Prometheus Pod未运行"
fi

echo ""
echo "SmartGate:"
SG_POD=$(kubectl get pods -n $NAMESPACE -l app=smartgate -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -n "$SG_POD" ]; then
    kubectl get pod $SG_POD -n $NAMESPACE -o jsonpath='{.status.phase}' 2>/dev/null && echo " - $SG_POD"
    kubectl get pod $SG_POD -n $NAMESPACE -o jsonpath='  Ready: {.status.containerStatuses[0].ready}' 2>/dev/null && echo ""
    echo "  SmartGate日志（最后10行）:"
    kubectl logs $SG_POD -n $NAMESPACE --tail=10 2>/dev/null | head -10 || echo "  无法获取日志"
else
    echo "❌ SmartGate Pod未运行"
fi

echo ""
echo "kube-state-metrics:"
KSM_POD=$(kubectl get pods -n $NAMESPACE -l app=kube-state-metrics -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -n "$KSM_POD" ]; then
    kubectl get pod $KSM_POD -n $NAMESPACE -o jsonpath='{.status.phase}' 2>/dev/null && echo " - $KSM_POD"
    kubectl get pod $KSM_POD -n $NAMESPACE -o jsonpath='  Ready: {.status.containerStatuses[0].ready}' 2>/dev/null && echo ""
else
    echo "❌ kube-state-metrics Pod未运行"
fi

echo ""
echo "node-exporter:"
NE_PODS=$(kubectl get pods -n $NAMESPACE -l app=node-exporter -o jsonpath='{.items[*].metadata.name}' 2>/dev/null)
if [ -n "$NE_PODS" ]; then
    for pod in $NE_PODS; do
        kubectl get pod $pod -n $NAMESPACE -o jsonpath='{.status.phase}' 2>/dev/null && echo " - $pod"
    done
else
    echo "⚠️  node-exporter未部署（可能已在配置中禁用）"
fi

echo ""
echo "=========================================="
echo "7. 端口转发测试"
echo "=========================================="
echo ""

# 检查Prometheus
if [ -n "$PROM_POD" ]; then
    echo "✅ Prometheus Pod: $PROM_POD"
    echo "   访问命令: kubectl port-forward -n $NAMESPACE svc/prometheus-service 9090:9090"
    echo "   访问地址: http://localhost:9090"
else
    echo "❌ Prometheus未部署"
fi

echo ""

# 检查SmartGate
if [ -n "$SG_POD" ]; then
    echo "✅ SmartGate Pod: $SG_POD"
    echo "   查看日志: kubectl logs $SG_POD -n $NAMESPACE -f"
    echo "   查看配置: kubectl exec $SG_POD -n $NAMESPACE -- ls -la /shared 2>/dev/null || echo '无法访问配置目录'"
else
    echo "❌ SmartGate未部署"
    echo "   检查配置: grep 'enable_smartgate' monitor-plan.tfvars"
fi

echo ""

# 检查kube-state-metrics
if [ -n "$KSM_POD" ]; then
    echo "✅ kube-state-metrics Pod: $KSM_POD"
    echo "   Metrics端口: 8080"
    echo "   访问命令: kubectl port-forward -n $NAMESPACE $KSM_POD 8080:8080"
    echo "   测试: curl http://localhost:8080/metrics"
else
    echo "❌ kube-state-metrics未部署"
fi

echo ""

# 检查node-exporter
if [ -n "$NE_PODS" ]; then
    echo "✅ node-exporter Pods: $NE_PODS"
    echo "   Metrics端口: 9100"
    echo "   访问命令: kubectl port-forward -n $NAMESPACE <pod-name> 9100:9100"
else
    echo "⚠️  node-exporter未部署（可能已在配置中禁用）"
    echo "   检查配置: grep 'enable_node_exporter' monitor-plan.tfvars"
fi

echo ""
echo "=========================================="
echo "检查完成！"
echo "=========================================="

