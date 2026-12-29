---
title: Docker、1Panel 与开机自启
icon: server
order: 4
category:
  - 使用指南
---

把机器人放在云服务器上 24 小时挂机时，推荐使用 **Docker Compose / 1Panel** 或 **Linux `systemd` 开机自启**。

## Docker Compose 部署

### 1. 启动容器

::: code-tabs#docker-compose

@tab 标准版（含 WebUI 网页控制台）

在 `Philia` 目录下直接启动（镜像已预装 `Philia-WebUI`，所有配置与数据保存在宿主机的 `./Project` 目录中）：

```yaml
services:
  philia-webui:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: philia-webui
    restart: unless-stopped
    ports:
      - "2530:2530"
    volumes:
      - ./Project:/app/Project
    command: ["node", "lib/main.js", "webui", "--host", "0.0.0.0", "--port", "2530"]
```

启动并查看首次生成的 WebUI 登录链接与密码：

```sh
docker compose up -d
docker compose logs philia-webui
```

@tab 轻量单文件版（`philia-rs`）

如果你只需要跑单个协议端或 Rust 插件实例：

```yaml
services:
  philia-rs:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: philia-rs
    restart: unless-stopped
    environment:
      - PHILIA_LOG=info
    volumes:
      - ./Project:/data/Project
      - ./plugin:/data/plugin
    ports:
      - "2530:2530"
    command: ["webui", "--host", "0.0.0.0", "--port", "2530", "--root", "/data"]
```

```sh
docker compose up -d
docker compose logs -f philia-rs
```

:::

### 2. 找到 WebUI 登录密码

首次启动后有两种方式获取密码：

- 看上面的 `docker compose logs philia-webui` 输出，里面会打印一条带 `?token=...` 的免密登录链接。
- 直接打开宿主机挂载目录下的 **`./Project/WebUI/config.yml`**，里面的 `access_token` 就是当前登录密码。

::: warning 安全提醒
如果服务器有公网 IP，建议不要把 `2530` 端口直接对公网裸奔，最好绑域名走 HTTPS 反向代理（见下方 1Panel / Nginx 配置），或者把端口映射改成 `"127.0.0.1:2530:2530"` 再通过 SSH 隧道 / 反向代理访问。
:::

## 1Panel / Nginx 反向代理配置

通过域名（例如 `https://bot.example.com`）访问 WebUI 时，**必须开 WebSocket 并在 WebUI 里填上你的公网域名**，否则网页会提示实时连接断开：

1. 在 1Panel **容器 → 编排** 中创建并启动上面的编排。
2. 在 1Panel **网站**（或 Nginx / Caddy）中新建反向代理，目标填 `http://127.0.0.1:2530`，**务必勾选开启 WebSocket 支持**。
3. 先登录一次 WebUI，点击右上角 **齿轮图标（系统设置）**（或直接编辑 `Project/WebUI/config.yml`）：
   - 开启 **信任反向代理**（`trust_proxy: true`）
   - **公网访问地址** 填入你的完整 HTTPS 域名（如 `public_url: https://bot.example.com`，末尾不要带 `/`）
4. 保存后刷新网页即可正常建立实时日志与状态连接。

## Linux `systemd` 开机自启（非 Docker 部署）

如果你是直接在 Linux 宿主机上装的 `Philia` 或 `philia-rs`，可以用内置命令一键注册开机自启服务：

::: code-tabs#systemd

@tab 标准版（让 WebUI 开机自启，并在网页里托管所有机器人实例）

```sh
# 在 Philia 安装目录（例如 /opt/philia）下执行，生成并写入 systemd 服务
sudo tee /etc/systemd/system/philia-webui.service > /dev/null << 'EOF'
[Unit]
Description=Philia WebUI Control Plane
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/philia
ExecStart=/usr/bin/env node lib/main.js webui --host 127.0.0.1 --port 2530
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now philia-webui
sudo systemctl status philia-webui
```

也可以只把某一个单独的项目实例设为开机自启：

```sh
sudo node . service systemd --project Project/Impl/NapCat --user root --write --out /etc/systemd/system/philia.service
sudo systemctl daemon-reload
sudo systemctl enable --now philia
```

@tab 轻量版（`philia-rs`）

```sh
sudo philia-rs service systemd   --root /opt/philia   --dir /opt/philia/Project/Impl/NapCat   --user root   --name philia-rs   --exec /usr/local/bin/philia-rs   --write /etc/systemd/system/philia-rs.service

sudo systemctl daemon-reload
sudo systemctl enable --now philia-rs
```

:::

日常运维命令：

- **看实时输出日志**：`sudo journalctl -u philia-webui -f`
- **重启服务**：`sudo systemctl restart philia-webui`
- **停止服务**：`sudo systemctl stop philia-webui`
