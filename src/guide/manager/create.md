---
title: 创建项目
icon: circle-info
order: 2
category:
  - 使用指南
---

一套能正常收发消息的机器人，通常由两部分配对组成：

1. **实现端（`Project/Impl/*`）**：负责跟聊天平台打交道（比如连 NapCat/Lagrange 的 `OneBotv11`、直接登 QQ 的 `Philia-Impl-ICQQ`、或连 `Milky`）。
2. **应用端（`Project/App/*`）**：负责具体的聊天指令和业务功能（比如一键托管或桥接 **Yunzai** 的 `Philia-App-Yunzai`、托管 **GsCore** 的 `philia-rs-app-gscore`，以及各类聊天功能插件）。

## 在 TUI 或 WebUI 中创建

- **网页创建**：打开 [WebUI](./webui.md) → **概览 → 新建项目**，按页面提示填表保存。
- **终端创建**：运行 `node . tui`（或 `philia-rs tui`）→ **创建项目**，选实现端或应用端后按提示回车填写，配置文件会自动生成在 `Project/Impl/<项目名>/config.yml` 或 `Project/App/<项目名>/config.yml`。

## 两边怎么连起来？（核心配对原则）

实现端和应用端通过配置里的 `philia` 字段互相通信，只要记住**“一头当服务端（`Server`），另一头当客户端（`Client`）连过去”**就行：

- **两头都在同一台电脑/容器里（最常见）**：
  - 实现端选 `type: Socket`、`role: Server`、`path` 留默认 `Philia`；
  - 应用端选 `type: Socket`、`role: Client`，目标直接选刚才创建好的实现端（配置里会写成 `Impl/<你的实现端文件夹名>`）。
- **两头在不同服务器/不同容器里（跨机连接）**：
  - 服务端选 `type: WebSocket`（填端口号如 `2536`）或 `type: Socket`（填 `tcp://0.0.0.0:2536`）；
  - 客户端选同样的 `type`，`path` 填对端地址（如 `ws://服务器IP:2536` 或 `tcp://服务器IP:2536`）；
  - **跨公网/局域网强烈建议加密码**：在两边的 `philia.opts`（或连接设置）里填上完全相同的 `access_token`，防止端口被陌生人恶意连上乱发消息！

## 常见配置模板参考

::: code-tabs#config

@tab NapCat / LLOneBot (OneBotv11 实现端)

```yaml
# Project/Impl/NapCat/config.yml
id: 01JSRMV07VY3B4H227FYWEMKM9
name: OneBotv11
server:
  type: ws-reverse # 让 NapCat 主动反向连过来；去 NapCat 那边新建反向 WS 填 ws://127.0.0.1:2536
  path: 2536
  access_token: "" # 如果 NapCat 设了 Token，两边填一样的
philia:
  name: Philia
  type: Socket
  role: Server
  path: Philia
```

@tab Milky 实现端

```yaml
# Project/Impl/Milky/config.yml
id: 01JSRN5WPSWXW7P6EHP8Q65FGB
name: Milky
server: http://127.0.0.1:3000 # Milky 协议端地址
access_token: "" # 可选鉴权 Token
philia:
  name: Philia
  type: Socket
  role: Server
  path: Philia
```

@tab 应用端插件（同机连实现端）

```yaml
# Project/App/MyPlugin/config.yml
id: 01JSRP00000000000000000001
name: template
command:
  prefix: "/"
  split: " "
philia:
  name: Philia
  type: Socket
  role: Client
  path:
    - Impl/NapCat # 直接填上面实现端在 Project/ 下的相对名字即可，支持填多条同时连多个号
```

@tab 跨机器带密码连接（WebSocket）

```yaml
# 机器 A（实现端 philia 段）：监听 9400 端口并开启密码
philia:
  name: Philia
  type: WebSocket
  role: Server
  path: 9400
  opts:
    access_token: "换成你自己的强密码"

# 机器 B（应用端 philia 段）：带相同密码连过去
philia:
  name: Philia
  type: WebSocket
  role: Client
  path:
    - ws://机器A的IP:9400
  opts:
    access_token: "换成你自己的强密码"
```

:::
