---
title: WebUI 可视化控制台
icon: laptop-code
order: 5
category:
  - 使用指南
---

`TRSSo/Philia-WebUI` 是 Philia 生态的官方可视化管理控制台，支持作为托管应用插件（`Project/App/WebUI`）或命令行快捷入口（`node . webui` / `philia-rs webui`）运行，并完整适配桌面浏览器与手机端独立 PWA。

## 安装与启动

### 1. 安装插件到工作区

```sh
git clone -b lib --depth 1 https://github.com/TRSSo/Philia-WebUI plugin/Philia-WebUI
pnpm i
```

### 2. 两种运行方式

- **方式一：作为托管服务项目运行（推荐生产环境）**
  在 `node . tui`（或 `philia-rs tui`）中选择 **创建项目 → 应用端 → `Philia-WebUI`**，生成 `Project/App/<实例名>/config.yml`，随后通过 `node . run Project/App/<实例名>` 或 TUI 启动。
- **方式二：命令行直接启动**
  在工作区根目录执行：
  ```sh
  node . webui --host 127.0.0.1 --port 2530 --open
  ```
  可使用 `--config <路径>` 显式指定配置文件；默认使用 `Project/WebUI/config.yml`（若该文件不存在且存在旧路径 `Project/App/WebUI/config.yml`，会自动回退读取）。首次启动会自动生成高强度随机访问密钥并打印一次性免密登录链接（Magic Link，访问后通过 `302` 交换为 `HttpOnly` 会话 Cookie，避免 URL 长期暴露密钥）。

## 核心功能特性

### 鉴权、只读角色、持久化会话与审计日志

- **管理员 / 只读访客 RBAC（`viewer_token`）**：在 `Project/WebUI/config.yml` 中可选配置 `viewer_token` 作为只读访问令牌；`viewer` 会话仅可浏览项目状态、配置只读视图、拓扑与实时日志，所有写操作与敏感接口（`/api/v1/settings`、`/api/v1/workspace/backup`、`/api/v1/audit`）均返回 `403` 并在界面中自动隐藏写入按钮。`GET /api/v1/auth/status` 会返回当前会话的 `role`（`admin` 或 `viewer`）。
- **操作审计日志（`audit.jsonl`）**：所有变更性 `/api/v1/*` 请求均以追加方式写入 `config.yml` 同级目录的 `audit.jsonl`（单文件超过 5 MB 自动轮转为 `audit.jsonl.1`），管理员可通过 `GET /api/v1/audit` 查询。
- **跨重启持久化哈希会话（`sessions.json`）**：所有有效登录会话均经 `SHA-256` 哈希后以 `0600` 权限原子写入 `config.yml` 同级目录的 `sessions.json`，服务重启不会踢出已登录的桌面端或手机端管理员，过期会话在启动与登录时自动清理。
- **在线轮换访问密钥（`POST /api/v1/auth/rotate-token`）**：点击顶栏钥匙按钮可随时生成随机新密钥或设置不少于 8 位的自定义密钥，新密钥会保留注释原子写回 `config.yml`，同时吊销旧会话并为当前浏览器无缝续签新 Cookie。
- **在线系统设置弹窗（`GET / PUT /api/v1/settings`）**：点击顶栏齿轮按钮可直接在网页或手机上热更新并持久化以下参数：
  - `trust_proxy`：信任反向代理转发的 `X-Forwarded-Proto` 头以自动启用 `Secure` Cookie。
  - `public_url`：外部反向代理公网地址（如 `https://philia.example.com`），自动纳入 WebSocket `Origin` 校验白名单。
  - `session_ttl_hours`：登录会话有效期（小时，默认 `168` 即 7 天）。
  - `auto_restart`：托管项目异常退出自动重启开关。
  - `alert_webhook_url`：告警推送地址（兼容通用 JSON POST Webhook 与 iOS Bark 推送链接）。
  - `plugin_registry_url`：自定义远程插件市场 JSON 目录地址。

### 项目全生命周期与 `CRASH_LOOP` 熔断守护

- **Schema 驱动配置与源码双模编辑**：自动读取各实现端与应用端导出的 JSON Schema Draft 2020-12 + `x-philia` 元数据渲染可视化表单，原生支持嵌套对象列表（`object-list`）、键值对映射（`kv-map`）以及端点连通性探测按钮（`POST /api/v1/projects/:kind/:name/config/probe`）；复杂 Schema（如递归 `$ref` 或对象 `oneOf` 联合）会标记并支持一键跳转 YAML AST 源码编辑器。
- **Notice 交互式认证弹窗**：实时展示 ICQQ 等实现端上报的二维码（含过期倒计时与一键复制链接）、滑块验证码跳转与手动 Ticket 回退输入框、设备锁与短信验证码输入。
- **指数退避自愈与熔断重置**：开启 `auto_restart` 后，运行中项目若非人工停止而意外断开 `Manager` 套接字，控制台将按指数退避（最高 30 秒）自动拉起；若 120 秒内连续崩溃达 5 次，项目状态切换为独立的 **`CRASH_LOOP`（熔断保护）** 并触发 Webhook 告警，卡片上提供 **重置熔断并重启** 一键恢复按钮。

### 1 小时指标趋势、实时拓扑图、多项目日志与双模 WebTTY

- **1 小时滚动指标趋势（Sparklines）**：服务端为每个运行中实例维护 360 点环形缓冲区（10 秒采样间隔），通过 `GET /api/v1/projects/:kind/:name/metrics/history?window=15m|1h` 暴露并在概览卡片中绘制内联 SVG 趋势折线。
- **实时规范化拓扑图**：结合静态配置与 `ProjectManager` `listConnections` 实时 RPC 状态，动态合成内部实现端、应用端、`WebTTY` 沙盒以及外部接入节点（如携带 `meta.name: "TRSS-Yunzai"` 的外部 Yunzai 实例）。
- **多项目日志合并与导出**：实时日志控制台支持同时勾选多个实例按时间顺序合并展示（带实例来源标签），支持一键导出 `.log` / `.jsonl` 文件，并支持历史 Zstandard（`.log.zst`）压缩日志在线解压预览与双向 RPC 数据帧实时抓包。
- **Server / Client 双模 WebTTY 沙盒**：既可作为虚拟实现端（`Server`）调试应用插件，也可作为客户端（`Client`）主动连接任意本地 Socket 或远程 WebSocket 节点模拟收发群聊、私聊、戳一戳与文件事件。

### 移动端 6 栏 PWA 与完整插件生命周期管理

- **可安装独立 PWA**：内置 `/manifest.webmanifest`、二进制 `192x192` / `512x512` PNG 图标与 `/sw.js` 离线外壳 Service Worker，支持在 Android Chrome 与 iOS Safari 添加至主屏幕全屏运行；小屏下底部固定提供 **6 栏单手拇指导航**（`概览 / 配置 / 拓扑 / 日志 / 终端 / 插件`）及安全区边距适配。
- **插件市场、更新检查与卸载**：支持远程 `plugin_registry_url` 目录合并、按 `TypeScript` / `Rust` 运行时与关键字筛选、优先探测 `lib` 预编译分支一键克隆、`POST /api/v1/plugins/:name/check-update` 远端提交检查、干净工作区下的 `resetToRemote` 分叉恢复，以及带项目引用保护的 `DELETE /api/v1/plugins/:name` 安全卸载。
