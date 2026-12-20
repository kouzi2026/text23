# 部署说明（两套，按需取用）

本仓库 = new-api 网关完整源码 + 两套部署文件。

## 一、Cloudflare 发布界面（前端壳，免费）

把 new-api 的 Web 控制台发到 Cloudflare，`/api`、`/v1` 等路径反代到你自己的后端
（在 Cloudflare 给 Worker 配 `GATEWAY_URL` 变量，填你后端的公网地址即可）。

```
worker.js        静态控制台 + API 反向代理（未配 GATEWAY_URL 时 /api 返回 503 提示）
wrangler.jsonc   静态资源指向 web/dist
build.sh         构建前端并部署（Cloudflare 构建命令: sh build.sh）
package.json     wrangler 依赖
```

> 注意：Cloudflare 免费计划不能运行 Go 后端（Containers 需 Workers 付费档）。
> 所以这条路只发布"界面"，功能要等 GATEWAY_URL 指向一个真实后端才通。

## 二、本地/家机运行后端（含界面，Docker 一条命令）

在后端机器上（Linux/NAS/Windows 均可，需装 Docker）：

```bash
docker compose -f docker-compose.home.yml up -d --build
# 或一键: sh deploy-home.sh
```

- 两个容器：`new-api`（Go 网关，含内嵌 Web 前端，只绑 127.0.0.1:3000）
  + `caddy`（443 反代，自动 Let's Encrypt 证书，域名 textzf.himzf.dpdns.org，
  改域名只需改 Caddyfile）
- 数据持久化：`./data/one-api.db`（SQLite）、`./logs/`，重建容器不丢数据

常用变量（`docker-compose.home.yml` 里，按需改）：

| 变量 | 默认 | 说明 |
|---|---|---|
| `SESSION_SECRET` | （建议设随机串） | 多节点/长期部署必填 |
| `DEFAULT_LANGUAGE` | zh-CN | 日志与默认消息语言 |
| `TRUSTED_PROXIES` | none | 走 Caddy 反代时保持 none |
| `SQL_DSN` | （SQLite） | 要接 MySQL/PostgreSQL 时取消 compose 里对应注释 |

验证：`curl http://127.0.0.1:3000/api/status` 返回 `{"success":true,...}` 即正常，
浏览器打开初始化向导创建管理员账号，再到「渠道」加上游 API Key。
