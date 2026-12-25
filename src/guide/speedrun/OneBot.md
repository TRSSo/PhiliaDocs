---
title: OneBot v11 / Milky 桥接
icon: circle-info
order: 3
category:
  - 使用指南
  - 速通教程
  - OneBot
---

## 介绍

除了直接运行原生 Philia 插件或接入 [Yunzai](./Yunzai.md) 外，Philia 同时内置了 **OneBot v11 实现端**、**Milky 1.3 实现端** 与 **OneBot v11 应用端**。

借助「实现端 + OneBot v11 应用端」组合，你可以：

- **协议转换**：将仅支持 **Milky 1.3** 的协议端无缝转换为标准 **OneBot v11** 接口（正向或反向 WebSocket），供现有 OneBot v11 框架直接接入。
- **跨机安全复用**：将单台协议端通过 Philia 高性能 RPC（支持 MsgPack 与 ZSTD 压缩）分发给本机或远程多台应用端实例。

## 场景一：本机 Milky 转 OneBot v11（TCP Socket 跨语言通用模式）

TypeScript（`TRSSo/Philia`）与 Rust（`TRSSo/philia-rs`）在 Linux、macOS、Windows 全平台均支持通过本地 Socket（如 `Philia` / `Impl/MilkyBot`）或 `tcp://127.0.0.1:<端口>` 无缝混跑互通。

### 1. 创建 Milky 实现端

新建 `Project/Impl/MilkyBot/config.yml`（或在 `node . tui` 中交互创建）：

```yaml
id: 01JSRQ10000000000000000001
name: Milky
server: http://127.0.0.1:3000
access_token: "your-milky-token" # 可选：TS 与 philia-rs 均支持发送 Bearer 鉴权请求头
philia:
  name: Philia
  type: Socket
  role: Server
  path: tcp://127.0.0.1:9401 # 同机部署（含跨 TS/RS）也可直接填本地名 Philia
```

### 2. 创建 OneBot v11 应用端桥接器

新建 `Project/App/OB11Adapter/config.yml`，以正向 WebSocket（`type: ws`）对外暴露端口 `2536` 供下游 OneBot v11 应用连接（若下游框架作为反向 WS 应用端服务器监听，可将 `server.type` 改为 `ws-reverse` 并填写 `ws://127.0.0.1:端口`）：

```yaml
id: 01JSRQ10000000000000000002
name: OneBotv11
server:
  type: ws
  path: 2536
philia:
  name: Philia
  type: Socket
  role: Client
  path:
    - tcp://127.0.0.1:9401 # 同机部署（含跨 TS/RS）也可直接填 Impl/MilkyBot
```

### 3. 启动两个项目（请先启动 Server 端）

使用 TypeScript 运行时（`TRSSo/Philia`）：

```sh
# 方式 A：通过 TUI 后台启动两个项目
node . tui

# 方式 B：分别在两个终端前台启动
node . run Project/Impl/MilkyBot
node . run Project/App/OB11Adapter
```

或使用 Rust 运行时（`TRSSo/philia-rs`，也可一端用 TS、另一端用 Rust）：

```sh
philia-rs check Project/Impl/MilkyBot/config.yml
philia-rs check Project/App/OB11Adapter/config.yml --kind app
philia-rs run Project/Impl/MilkyBot
philia-rs run Project/App/OB11Adapter
```

## 场景二：跨主机 OneBot v11 转发（WebSocket RPC）

若协议端（如 NapCat / Lagrange / LLOneBot）运行在主机 A，而应用框架运行在主机 B，只需将 `philia.type` 切换为 `WebSocket`（或使用 `Socket` 的 `tcp://host:port`）：

- **主机 A（`Project/Impl/OB11HostA/config.yml`）**：`philia` 设为 `type: WebSocket`、`role: Server`、`path: 9400`（注：`philia-rs` 填纯数字端口时默认绑定 `127.0.0.1:9400`，跨机暴露可填 `path: "0.0.0.0:9400"` 或配合反向代理）。
- **主机 B（`Project/App/OB11HostB/config.yml`）**：`philia` 设为 `type: WebSocket`、`role: Client`、`path: ["ws://主机A地址:9400"]`。

两端连接建立后会自动协商编码与压缩格式（WebSocket 默认开启压缩优先，协商使用 `MsgPack` + `ZSTD`），并在连接成功后向下游推送 OneBot v11 `meta_event.lifecycle.connect` 事件。
