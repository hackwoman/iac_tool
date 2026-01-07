// ESB访问计数服务
// 简单的Node.js HTTP服务器，提供访问计数统计

const http = require('http');
const fs = require('fs');
const path = require('path');

const COUNTER_FILE = '/tmp/esb-counter.txt';
const PORT = 9090;

// 读取计数器
function readCounter() {
    try {
        const data = fs.readFileSync(COUNTER_FILE, 'utf8');
        return parseInt(data.trim(), 10) || 0;
    } catch (err) {
        return 0;
    }
}

// 写入计数器
function writeCounter(count) {
    fs.writeFileSync(COUNTER_FILE, count.toString(), 'utf8');
}

// 增加计数
function incrementCounter() {
    const count = readCounter();
    const newCount = count + 1;
    writeCounter(newCount);
    return newCount;
}

// 创建HTTP服务器
const server = http.createServer((req, res) => {
    // 设置CORS头，允许跨域访问
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
    res.setHeader('Content-Type', 'application/json; charset=utf-8');

    // 处理OPTIONS预检请求
    if (req.method === 'OPTIONS') {
        res.writeHead(200);
        res.end();
        return;
    }

    // API路由
    if (req.url === '/api/counter' || req.url === '/api/counter/') {
        if (req.method === 'GET') {
            // 获取当前计数
            const count = readCounter();
            res.writeHead(200);
            res.end(JSON.stringify({
                success: true,
                count: count,
                message: `当前访问计数: ${count}`
            }));
        } else if (req.method === 'POST') {
            // 增加计数
            const newCount = incrementCounter();
            res.writeHead(200);
            res.end(JSON.stringify({
                success: true,
                count: newCount,
                message: `访问计数已更新: ${newCount}`
            }));
        } else {
            res.writeHead(405);
            res.end(JSON.stringify({ success: false, error: 'Method not allowed' }));
        }
    } else if (req.url === '/api/stats' || req.url === '/api/stats/') {
        // 获取统计信息
        const count = readCounter();
        res.writeHead(200);
        res.end(JSON.stringify({
            success: true,
            totalVisits: count,
            service: 'ESB Node 1',
            timestamp: new Date().toISOString()
        }));
    } else {
        // 默认返回主页（如果配置了nginx代理）
        res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
        res.end(`
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                <title>ESB Counter Service</title>
            </head>
            <body>
                <h1>ESB访问计数服务</h1>
                <p>API端点:</p>
                <ul>
                    <li>GET /api/counter - 获取当前计数</li>
                    <li>POST /api/counter - 增加计数</li>
                    <li>GET /api/stats - 获取统计信息</li>
                </ul>
            </body>
            </html>
        `);
    }
});

server.listen(PORT, '0.0.0.0', () => {
    console.log(`ESB计数服务已启动，监听端口 ${PORT}`);
    console.log(`计数器文件: ${COUNTER_FILE}`);
});

