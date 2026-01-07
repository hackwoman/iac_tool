#!/bin/bash
# 节点控制脚本 - 快速控制Kubernetes节点的开关

NAMESPACE="ns-24maktta"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 显示状态
show_status() {
    echo -e "\n${YELLOW}=== 当前节点状态 ===${NC}"
    kubectl get deployments -n $NAMESPACE -o custom-columns=NAME:.metadata.name,REPLICAS:.spec.replicas,READY:.status.readyReplicas,AVAILABLE:.status.availableReplicas
    echo ""
    kubectl get pods -n $NAMESPACE -o wide
    echo ""
}

# 停止节点
stop_node() {
    local node=$1
    echo -e "${YELLOW}正在关闭 $node...${NC}"
    kubectl scale deployment/$node --replicas=0 -n $NAMESPACE
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ $node 已关闭${NC}"
        sleep 2
        show_status
    else
        echo -e "${RED}✗ 关闭 $node 失败${NC}"
        return 1
    fi
}

# 启动节点
start_node() {
    local node=$1
    echo -e "${YELLOW}正在启动 $node...${NC}"
    kubectl scale deployment/$node --replicas=1 -n $NAMESPACE
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ $node 已启动${NC}"
        sleep 3
        show_status
    else
        echo -e "${RED}✗ 启动 $node 失败${NC}"
        return 1
    fi
}

# 主逻辑
case "$1" in
    stop-webapp1)
        stop_node "webapp1"
        ;;
    start-webapp1)
        start_node "webapp1"
        ;;
    stop-webapp2)
        stop_node "webapp2"
        ;;
    start-webapp2)
        start_node "webapp2"
        ;;
    stop-esb1)
        stop_node "esb1"
        ;;
    start-esb1)
        start_node "esb1"
        ;;
    stop-lb)
        stop_node "nginx-lb"
        ;;
    start-lb)
        start_node "nginx-lb"
        ;;
    stop-prometheus)
        stop_node "prometheus"
        ;;
    start-prometheus)
        start_node "prometheus"
        ;;
    stop-smartgate)
        stop_node "bonree-smartgate"
        ;;
    start-smartgate)
        start_node "bonree-smartgate"
        ;;
    stop-kube-state-metrics)
        stop_node "kube-state-metrics"
        ;;
    start-kube-state-metrics)
        start_node "kube-state-metrics"
        ;;
    stop-monitoring)
        echo -e "${YELLOW}正在关闭所有监控组件...${NC}"
        stop_node "prometheus"
        stop_node "bonree-smartgate"
        stop_node "kube-state-metrics"
        ;;
    start-monitoring)
        echo -e "${YELLOW}正在启动所有监控组件...${NC}"
        start_node "kube-state-metrics"
        start_node "prometheus"
        start_node "bonree-smartgate"
        ;;
    stop-all)
        echo -e "${YELLOW}正在关闭所有节点...${NC}"
        stop_node "webapp1"
        stop_node "webapp2"
        stop_node "esb1"
        stop_node "nginx-lb"
        stop_node "prometheus"
        stop_node "bonree-smartgate"
        stop_node "kube-state-metrics"
        ;;
    start-all)
        echo -e "${YELLOW}正在启动所有节点...${NC}"
        start_node "nginx-lb"
        start_node "webapp1"
        start_node "webapp2"
        start_node "esb1"
        start_node "kube-state-metrics"
        start_node "prometheus"
        start_node "bonree-smartgate"
        ;;
    status)
        show_status
        ;;
    *)
        echo -e "${YELLOW}节点控制脚本${NC}"
        echo ""
        echo "用法: $0 {命令}"
        echo ""
        echo "命令列表:"
        echo "  stop-webapp1    - 关闭 webapp1 节点"
        echo "  start-webapp1   - 启动 webapp1 节点"
        echo "  stop-webapp2    - 关闭 webapp2 节点"
        echo "  start-webapp2   - 启动 webapp2 节点"
        echo "  stop-esb1       - 关闭 esb1 节点"
        echo "  start-esb1      - 启动 esb1 节点"
        echo "  stop-lb         - 关闭负载均衡器"
        echo "  start-lb        - 启动负载均衡器"
        echo ""
        echo "监控组件:"
        echo "  stop-prometheus  - 关闭 Prometheus"
        echo "  start-prometheus - 启动 Prometheus"
        echo "  stop-smartgate   - 关闭 SmartGate"
        echo "  start-smartgate  - 启动 SmartGate"
        echo "  stop-kube-state-metrics - 关闭 kube-state-metrics"
        echo "  start-kube-state-metrics - 启动 kube-state-metrics"
        echo "  stop-monitoring  - 关闭所有监控组件"
        echo "  start-monitoring - 启动所有监控组件"
        echo ""
        echo "批量操作:"
        echo "  stop-all        - 关闭所有节点（包括应用和监控）"
        echo "  start-all       - 启动所有节点（包括应用和监控）"
        echo "  status          - 显示当前状态"
        echo ""
        echo "示例:"
        echo "  $0 stop-webapp1    # 关闭 webapp1"
        echo "  $0 status          # 查看状态"
        echo "  $0 start-webapp1   # 启动 webapp1"
        exit 1
        ;;
esac

