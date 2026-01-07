# 端口映射配置说明

## 端口分配规则

为了避免本地端口冲突，各服务的本地端口映射如下：

| 服务 | 集群内端口 | 本地映射端口 | 说明 |
|------|-----------|-------------|------|
| Prometheus | 9090 | 9090 | 监控平台 |
| ESB | 9090 | 9091 | 避免与Prometheus冲突 |
| WebApp负载均衡器 | 80 | 8080 | 通过Nginx负载均衡 |
| WebApp1 | 8080 | 8081 | 直接访问 |
| WebApp2 | 8080 | 8082 | 直接访问 |

## 访问命令

### Prometheus
```bash
kubectl port-forward -n ns-24maktta svc/prometheus-service 9090:9090
# 访问: http://localhost:9090
```

### ESB
```bash
kubectl port-forward -n ns-24maktta svc/esb1-svc 9091:9090
# 访问: http://localhost:9091
```

### WebApp负载均衡器
```bash
kubectl port-forward -n ns-24maktta svc/nginx-lb-service 8080:80
# 访问: http://localhost:8080
```

### WebApp1 (直接访问)
```bash
kubectl port-forward -n ns-24maktta svc/webapp1-svc 8081:8080
# 访问: http://localhost:8081
```

### WebApp2 (直接访问)
```bash
kubectl port-forward -n ns-24maktta svc/webapp2-svc 8082:8080
# 访问: http://localhost:8082
```

## 注意事项

1. **集群内端口**：服务在Kubernetes集群内的端口（Service端口）
2. **本地映射端口**：通过port-forward映射到本地的端口
3. **端口冲突**：如果两个服务都映射到同一个本地端口，会导致冲突
4. **同时运行**：可以同时运行多个port-forward，只要本地端口不冲突

## 快速访问脚本

使用 `access-services.sh` 脚本可以方便地访问各个服务：
```bash
./access-services.sh
```

## 端口冲突排查

如果遇到端口已被占用的错误：
```bash
# 查看占用端口的进程
lsof -i :9090
# 或
netstat -tlnp | grep 9090

# 停止占用端口的进程
pkill -f "port-forward.*9090"
```

