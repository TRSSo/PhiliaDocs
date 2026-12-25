---
title: Docker、1Panel 与 systemd 部署
icon: server
order: 4
category:
  - 使用指南
---

本节介绍使用 Docker Compose、1Panel 以及 Linux `systemd` 部署 `TRSSo/Philia`（TypeScript Node 24）或 `TRSSo/philia-rs`（Rust 原生）与 `Philia-WebUI` 的生产推荐配置。

## Docker Compose 部署

::: code-tabs#docker-compose

@tab TypeScript (`TRSSo/Philia` + `Philia-WebUI`)

`TRSSo/Philia` 仓库内置 `Dockerfile` 与双服务 `docker-compose.yml`（共享 `./Project` 持久化目录）：

```sh
docker compose up -d
docker compose logs -f philia philia-webui
```

你也可以按需自定义 `docker-compose.yml`：

```yaml
services:
  philia:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: philia
    restart: unless-stopped
    volumes:
      - ./Project:/app/Project
    command: ["node", ".", "run", "Project/Impl/Default"]

  philia-webui:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: philia-webui
    restart: unless-stopped
    depends_on:
      - philia
    ports:
      - "9400:9400"
    volumes:
      - ./Project:/app/Project
    command: ["node", ".", "run", "Project/App/WebUI"]
```

@tab Rust (`TRSSo/philia-rs`)

`TRSSo/philia-rs` 仓库内置多阶段静态构建 `Dockerfile`：

```yaml
services:
  philia-rs:
    build:
      context: .
      dockerfile: Dockerfile
    image: ghcr.io/trsso/philia-rs:latest
    container_name: philia-rs
    restart: unless-stopped
    environment:
      - RUST_LOG=info
      - PHILIA_LOG=info
    volumes:
      - ./Project:/app/Project
      - ./plugin:/app/plugin
    ports:
      - "9400:9400"
    command: ["run", "Project/Impl/Default", "--root", "/app"]
```

启动与查看日志：

```sh
docker compose up -d
docker compose logs -f philia-rs
```

:::

::: tip
如需使用 `philia-rs` 预编译二进制而非本地构建，可前往 [GitHub Releases](https://github.com/TRSSo/philia-rs/releases) 下载对应平台文件，并使用随 Release 发布的 `sha512sums.txt` 校验完整性：

```sh
sha512sum -c sha512sums.txt --ignore-missing
```
:::

## 1Panel 部署

1. 在 1Panel 面板进入 **容器 → 编排 → 创建编排**。
2. 将上方的 `docker-compose.yml` 内容粘贴到编辑器中，并将挂载路径改为宿主机持久化目录（如 `/opt/philia/Project:/app/Project`）。
3. 若通过反向代理（HTTPS）暴露 `Philia-WebUI`，请在 `Project/App/WebUI/config.yml` 中配置：

```yaml
trust_proxy: true
public_url: https://philia.example.com
auto_restart: true
```

4. 在 1Panel 网站反向代理中开启 **WebSocket 支持**，并确保转发 `X-Forwarded-Proto` 与 `Host` 请求头，以通过 WebSocket `Origin` 校验并自动启用 `Secure` 会话 Cookie。

## systemd 服务部署

TypeScript 与 Rust 运行时均内置了 `service systemd` 单元生成器：

::: code-tabs#systemd

@tab TypeScript (`TRSSo/Philia`)

```sh
# 预览服务单元内容
node . service systemd --project Project/Impl/Default --user philia

# 直接写入 /etc/systemd/system/philia.service 并启用
sudo node . service systemd --project Project/Impl/Default --user philia --write /etc/systemd/system/philia.service
sudo systemctl daemon-reload
sudo systemctl enable --now philia
sudo systemctl status philia
```

@tab Rust (`TRSSo/philia-rs`)

```sh
sudo philia-rs service systemd \
  --root /opt/philia \
  --dir Project/Impl/Default \
  --user philia \
  --exec /usr/local/bin/philia-rs | sudo tee /etc/systemd/system/philia-rs.service

sudo systemctl daemon-reload
sudo systemctl enable --now philia-rs
sudo systemctl status philia-rs
```

:::

## WebUI v4 生产配置建议

- **持久化哈希会话**：登录会话以 SHA-256 哈希形式原子持久化在 `config.yml` 同目录的 `sessions.json` 中，重启 WebUI 不会登出已登录的桌面端或移动端管理员，过期会话自动清理。
- **在线令牌轮换**：可在 WebUI 设置或通过 `POST /api/v1/auth/rotate-token` 在线设置或轮换管理员令牌，无需 SSH 手动修改 YAML。
- **移动端 PWA 与拇指导航**：支持添加到手机主屏幕（`/manifest.webmanifest`、`viewport-fit=cover`、`100dvh` 与安全区适配），小屏下自动提供底部固定拇指导航栏（`概览 / 配置 / 拓扑 / 终端 / 插件`）。
- **崩溃自动重启与 Webhook 告警**：开启 `auto_restart: true` 后，托管项目异常断开 Manager 套接字将按指数退避自动重启（120 秒内连续失败 5 次触发熔断并标记为 `CRASH_LOOP`），支持配置 `alert_webhook_url`（兼容通用 JSON Webhook 与 iOS Bark URL）推送熔断告警及紧急二维码/滑块通知。
- **动态插件市场**：内置 `Philia-Impl-ICQQ`、`Yunzai-Philia-Plugin`、`Philia-App-Template`、`philia-rs-app-template`，支持通过 `plugin_registry_url` 合并远程 JSON 目录并按运行时（`TS`/`Rust`）与关键字筛选。
