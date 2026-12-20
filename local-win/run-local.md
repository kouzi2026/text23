# 本机（Windows）一键还原运行环境

本目录 = 当时在本机跑通 new-api 所用的全部文件。拿到任意一台 Windows 机器即可还原。

## 文件清单

| 文件 | 大小 | 说明 |
|---|---|---|
| `go-windows-amd64.zip` | 71.5 MB | Go 1.26.10 便携版（官方 windows-amd64 zip），解压即用，无需安装 |
| `bun-windows-amd64.zip` | 77.9 MB | Bun 便携版，解压即用，无需安装 |
| `new-api-windows-amd64.zip` | 58.9 MB | **编译好的网关二进制 `new-api.exe`**（156.5 MB，前端已内嵌，解压即可运行） |
| `web-dist.zip` | 19.9 MB | 前端构建产物 `web/dist`（用于 Cloudflare 静态壳部署） |
| `one-api.db` | 0.9 MB | SQLite 数据库（当前为「初始化向导」状态：无 root 用户、无 setups 记录） |
| `start-new-api.ps1` | 0.5 KB | 启动脚本（设端口/语言等环境变量后运行 `new-api.exe`） |
| `reset-setup.py` | 0.6 KB | 重置初始化向导状态的脚本（清 setups/root 用户） |

## 三种用法

### A. 直接跑网关（最快，1 分钟）

```powershell
# 1) 解压 new-api-windows-amd64.zip，得到 new-api.exe
# 2) 把 one-api.db 放到 new-api.exe 同级目录（或设 SQLITE_PATH 指向它）
# 3) 运行:
powershell -ExecutionPolicy Bypass -File start-new-api.ps1
# 打开 http://localhost:3000/  -> 初始化向导
```

> 不需要 Go、不需要 Bun、不需要编译——`new-api.exe` 已含全部前端与逻辑。
> 默认 SQLite、默认语言 zh-CN、Redis 未启用（纯内存）。

### B. 重新编译源码（改了代码之后）

```powershell
# 1) 解压 go-windows-amd64.zip -> go/，解压 bun-windows-amd64.zip
# 2) 大陆网络必须设置 Go 代理（否则 proxy.golang.org 不可达，编译会卡死）:
$env:GOPROXY = "https://goproxy.cn,direct"
$env:GOSUMDB = "off"
# 3) 前端构建:
cd web; & <bun路径> install; & <bun路径> run build; cd ..
# 4) 后端编译:
& <go路径>\go\bin\go.exe build -o new-api.exe .
```

### C. 发布前端到 Cloudflare（静态壳）

`web-dist.zip` 解压到 `web/dist/` 后，按 `DEPLOY-README.md` 第一节走
（worker.js + wrangler.jsonc + `sh build.sh`）。

## 已知卡点记录（本次实际遇到并已解决）

- `proxy.golang.org` 在大陆不可达 → 用 `goproxy.cn` + `GOSUMDB=off` 解决
- 仓库自带的 `web/dist` 被 gitignore → 用本地 bun 构建补齐，`new-api.exe` 已内嵌

## 提示

- `one-api.db` 当前是重置后的「向导」状态；若你想要之前初始化过的账号
  （root 用户 himni），用备份 `one-api.db.bak-before-reset`（未打包，需另取）。
- 首次启动告警 `SESSION_COOKIE_SECURE` / `TRUSTED_PROXIES` 未设置，
  仅开发环境提示，不影响运行。
