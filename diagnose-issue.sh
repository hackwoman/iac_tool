#!/bin/bash

echo "=== 问题诊断脚本 ==="
echo ""

echo "1. 检查Pod状态..."
kubectl get pods -n ns-24maktta | grep -E "webapp|esb"

echo ""
echo "2. 检查ESB服务..."
kubectl get svc -n ns-24maktta esb1-svc

echo ""
echo "3. 测试ESB API（从WebApp Pod）..."
WEBAPP_POD=$(kubectl get pod -n ns-24maktta -l app=webapp1 -o jsonpath='{.items[0].metadata.name}')
echo "使用Pod: $WEBAPP_POD"
kubectl exec -n ns-24maktta $WEBAPP_POD -- sh -c 'echo "测试连接ESB:" && curl -s http://esb1-svc:9090/api/stats && echo ""'

echo ""
echo "4. 检查WebApp HTML内容..."
kubectl exec -n ns-24maktta $WEBAPP_POD -- cat /usr/share/nginx/html/index.html | grep -o "ESB_SERVICE.*" | head -1

echo ""
echo "5. 检查ESB服务日志..."
kubectl logs -n ns-24maktta -l app=esb1 --tail=5

echo ""
echo "6. 测试ESB服务（直接访问）..."
ESB_POD=$(kubectl get pod -n ns-24maktta -l app=esb1 -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n ns-24maktta $ESB_POD -- sh -c 'curl -s http://localhost:9090/api/stats && echo ""'

echo ""
echo "诊断完成！"
