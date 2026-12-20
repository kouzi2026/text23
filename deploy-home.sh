#!/bin/sh
# 家机一键部署: new-api 网关 + Caddy HTTPS (全部跑在本机)
# 用法: 把仓库整个目录放在家机上, 执行  sh deploy-home.sh
set -e

cd "$(dirname "$0")"

if ! command -v docker >/dev/null 2>&1; then
  echo "错误: 未检测到 docker。请先安装 Docker(与 docker compose 插件)。"
  echo "  Debian/Ubuntu: curl -fsSL https://get.docker.com | sh"
  exit 1
fi

# 构建镜像(首次约 3-5 分钟, 已用 goproxy.cn 加速; 之后秒级)
docker compose -f docker-compose.home.yml build

# 启动网关 + Caddy
docker compose -f docker-compose.home.yml up -d

echo
echo "================  已启动  ================"
echo "网关本地地址 : http://127.0.0.1:3000/  (先走初始化向导创建管理员账号)"
echo "HTTPS 域名   : https://textzf.himzf.dpdns.org/"
echo "查看日志     : docker compose -f docker-compose.home.yml logs -f new-api"
echo
echo "接下来要做的三件事:"
echo "  1) 浏览器打开 http://127.0.0.1:3000/ → 初始化向导建管理员账号 → 渠道页加上游 API Key"
echo "  2) 路由器端口转发 80/443 → 家机内网 IP"
echo "  3) dpdns.org 控制台把 textzf.himzf.dpdns.org 指向家机公网 IP(A 记录/DDNS)"
echo "     Caddy 会自动向 Let's Encrypt 申请证书; 域名生效后 https://textzf.himzf.dpdns.org/ 即可访问"
