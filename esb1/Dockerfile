# ESB计数服务Dockerfile
FROM node:18-alpine

WORKDIR /app

# 复制计数服务文件
COPY counter-server.js /app/counter-server.js

# 暴露端口
EXPOSE 9090

# 启动服务
CMD ["node", "counter-server.js"]

