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

@tab TypeScript (`TRSSo/Philia` + 内置 `Philia-WebUI`)

`TRSSo/Philia` 镜像默认预装 `plugin/Philia-WebUI`（可通过构建参数 `WITH_WEBUI=0` 关闭），并内置双服务 `docker-compose.yml`（共享 `./Project` 持久化目录，监听 `2530` 端口）：

```sh
docker compose up -d
docker compose logs -f philia philia-webui
```

示例 `docker-compose.yml`：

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
    command: ["node", "lib/main.js", "tty"]

  philia-webui:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: philia-webui
    restart: unless-stopped
    depends_on:
      - philia
    ports:
      - "2530:2530"
    volumes:
      - ./Project:/app/Project
    command: ["node", "lib/main.js", "webui", "--host", "0.0.0.0", "--port", "2530"]
```

@tab Rust (`TRSSo/philia-rs`)

`TRSSo/philia-rs` 仓库内置多阶段无头（Headless-safe）静态构建 `Dockerfile`：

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
      - ./Project:/data/Project
      - ./plugin:/data/plugin
    ports:
      - "2538:2538"
    command: ["run", "/data/Project/Impl/Default", "--root", "/data"]
```

启动与查看日志：

```sh
docker compose up -d
docker compose logs -f philia-rs
```

:::

::: tip
如需使用 `philia-rs` 或 `philia-rs-app-template` 预编译二进制而非本地构建，可前往 [GitHub Releases](https://github.com/TRSSo/philia-rs/releases) 下载对应平台文件，并使用随 Release 发布的 `sha512sums.txt` 校验完整性：

```sh
sha512sum -c sha512sums.txt --ignore-missing
```
:::

## 1Panel 部署

1. 在 1Panel 面板进入 **容器 → 编排 → 创建编排**。
2. 将上方的 `docker-compose.yml` 内容粘贴到编辑器中，并将挂载路径改为宿主机持久化目录（如 `/opt/philia/Project:/app/Project`）。
3. 若通过 HTTPS 反向代理暴露 `Philia-WebUI`，可在 WebUI 右上角 **系统设置** 弹窗或 `Project/WebUI/config.yml`（若不存在但存在旧路径 `Project/App/WebUI/config.yml`，会自动回退读取旧路径）中配置：

```yaml
trust_proxy: true
public_url: https://philia.example.com
auto_restart: true
session_ttl_hours: 168
```

4. 在 1Panel 网站反向代理中开启 **WebSocket 支持**，并确保转发 `X-Forwarded-Proto` 与 `Host` 请求头，以通过 WebSocket `Origin` 校验并自动启用 `Secure` 会话 Cookie。

## systemd 服务部署

TypeScript 与 Rust 运行时均内置了 `service systemd` 单元生成器，并支持通过 `--write` / `--out` 直接写入单元文件：

::: code-tabs#systemd

@tab TypeScript (`TRSSo/Philia`)

```sh
# 预览指定项目或 WebUI 服务单元内容
node . service systemd --project Project/Impl/Default --user philia

# 直接写入 /etc/systemd/system/philia.service 并启用
sudo node . service systemd --project Project/Impl/Default --user philia --write --out /etc/systemd/system/philia.service
sudo systemctl daemon-reload
sudo systemctl enable --now philia
sudo systemctl status philia
```

@tab Rust (`TRSSo/philia-rs`)

```sh
# 预览或通过 --write / --out 直接写入服务单元文件
sudo philia-rs service systemd \
  --root /opt/philia \
  --dir /opt/philia/Project/Impl/Default \
  --user philia \
  --name philia-rs \
  --exec /usr/local/bin/philia-rs \
  --write /etc/systemd/system/philia-rs.service

sudo systemctl daemon-reload
sudo systemctl enable --now philia-rs
sudo systemctl status philia-rs
```

:::

## WebUI 生产配置与更多功能

关于 `Philia-WebUI` 的完整功能说明（持久化会话、在线轮换密钥、系统设置弹窗、移动端 6 栏 PWA、`CRASH_LOOP` 熔断重置与插件市场），请参阅 [WebUI 可视化管理控制台](../manager/webui.md)。
