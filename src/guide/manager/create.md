---
title: 创建项目
icon: circle-info
order: 2
category:
  - 使用指南
---

## 功能介绍

用于创建一个项目的实例，提供[实现端](../../dev/design.md#philia-实现端-implementation)与[应用端](../../dev/design.md#philia-应用端-application)的创建，正常运行至少需要一个实现端与一个应用端。

## 创建步骤

打开项目管理器（`node . tui`），选择「创建项目」，依次选择端类型（实现端 `Impl` / 应用端 `App`）、协议或插件类型，并按提示填写配置，生成的配置文件保存在 `Project/<Impl|App>/<项目文件夹>/config.yml`。

实现端与应用端的 `philia` 通信段均可配置为[服务端或客户端](../../dev/design.md#客户端-服务器架构-c-s)：

- **服务端（`Server`）**：监听本地 Socket 路径、TCP 地址或 WebSocket 端口，等待对端连接；同时可按需附加单向 `http` 接口。
- **客户端（`Client`）**：填写一个或多个服务端地址列表（TUI 输入中支持使用英文逗号 `,` 分隔多个目标地址，保存时自动转为字符串数组），主动连接并自动重连。

::: important
为确保实现端与应用端正常对接，若实现端 `philia.role` 配置为 `Server`，则应用端应配置为 `Client`，反之亦然。
:::

## `philia` RPC 配置说明

| 字段      | 类型                              | 说明                                                                                                                                                 |
| --------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| `name`    | string                            | 通信端名称                                                                                                                                           |
| `type`    | `Socket` \| `WebSocket` \| `Http` | RPC 传输协议类型（`Http` 仅支持 `Client` 角色单向调用）                                                                                              |
| `role`    | `Server` \| `Client`              | 通信角色                                                                                                                                             |
| `path`    | string \| number \| string[]      | `Socket` 服务端为本地路径或 `tcp://host:port`（留空默认项目路径下的 `Philia`）；`WebSocket` 服务端为监听端口号；所有 `Client` 均为非空地址字符串数组 |
| `http?`   | `{ port, path?, access_token? }`  | 仅服务端可选：附加启动单向 HTTP RPC 服务                                                                                                             |
| `logger?` | `{ level?, max_lines? }`          | 通信层日志级别与保留行数                                                                                                                             |

## 常见 `config.yml` 示例

::: code-tabs#config

@tab OneBotv11 实现端

```yaml
# Project/Impl/NapCat/config.yml
id: 01JSRMV07VY3B4H227FYWEMKM9
name: OneBotv11
server:
  type: ws-reverse # 可选 ws（正向连接协议端）或 ws-reverse（反向监听等待协议端连接）
  path: 2536 # ws-reverse 为监听端口或 tcp://host:port；ws 为 ws://host:port
  access_token: "" # 可选鉴权 Token
philia:
  name: OneBotv11-Impl
  type: Socket
  role: Server
  path: Philia
manager:
  logger:
    level: INFO
    max_lines: 10000
```

@tab Milky 实现端

```yaml
# Project/Impl/Milky/config.yml
id: 01JSRN5WPSWXW7P6EHP8Q65FGB
name: Milky
server:
  url: http://127.0.0.1:3000 # Milky 服务端根地址（自动对接 /api/<action> 与 /event WebSocket）
  access_token: "" # 可选 Bearer Token
philia:
  name: Milky-Impl
  type: Socket
  role: Server
  path: Philia
```

@tab 插件应用端

```yaml
# Project/App/BotApp/config.yml
id: 01JSRP00000000000000000001
name: PluginApp
command:
  prefix: "/"
  split: " "
philia:
  name: BotApp
  type: Socket
  role: Client
  path:
    - ../../Impl/NapCat/Philia
```

@tab OneBotv11 应用端

```yaml
# Project/App/OB11Bridge/config.yml
id: 01JSRP00000000000000000002
name: OneBotv11
server:
  type: ws-reverse # 作为 OneBot v11 服务端监听，供下游 OneBot 应用连接（也可设为 ws 主动连接下游）
  path: 2537
  access_token: ""
philia:
  name: OB11Bridge
  type: Socket
  role: Client
  path:
    - ../../Impl/Milky/Philia
```

:::
