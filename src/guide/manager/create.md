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
- **客户端（`Client`）**：填写一个或多个服务端地址列表（TUI 输入中支持使用英文逗号 `,` 分隔多个目标地址，保存时自动裁剪空白并转为字符串数组），主动连接对端。

::: important

- 为确保实现端与应用端正常对接，若实现端 `philia.role` 配置为 `Server`，则应用端应配置为 `Client`，反之亦然。
- TypeScript 与 Rust 在 Linux、Windows、macOS 全平台均支持直接通过本地 `Socket`（包括工作区简写 `Impl/<名称>`、`unix://`、`file://`）、`tcp://` 或 `WebSocket` 跨语言互通（详见 [跨语言互通与兼容性](../../dev/interop.md)）。
  :::

## `philia` RPC 配置说明

| 字段      | 类型                                          | 说明                                                                                                                                                                                                                                                                 |
| --------- | --------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `name`    | string                                        | 通信端名称（默认 `"Philia"`，支持自定义名称；两端 TUI 均可自动发现本地 `Socket` `Server` 项目并读取其自定义 `path`）                                                                                                                                                 |
| `type`    | `Socket` \| `WebSocket`（Rust 另支持 `Http`） | RPC 传输协议类型；TypeScript 仅支持 `Socket` 与 `WebSocket`（单向 HTTP 通过下方 `http` 字段附加开启），Rust 另支持独立 `type: Http`                                                                                                                                  |
| `role`    | `Server` \| `Client`                          | 通信角色                                                                                                                                                                                                                                                             |
| `path`    | string \| number \| string[]                  | `Socket` `Server`：本地路径或 `tcp://host:port`（留空默认项目目录下的 `Philia`）；`WebSocket` `Server`：`1`–`65535` 整数端口号；所有 `Client`：非空地址字符串数组（TS `Socket` `Client` 裸名称如 `"Impl/NapCat"` 自动指向对应项目，自定义文件路径加 `file://` 前缀） |
| `opts?`   | object                                        | 可选连接参数（如 `meta`、`timeout`、`compress`、`limit`）                                                                                                                                                                                                            |
| `http?`   | `{ host?, port, path?, access_token? }`       | 可选：附加启动单向 HTTP RPC 监听服务（支持 `path` 路由前缀与 `access_token` Bearer / 查询参数鉴权）                                                                                                                                                                  |
| `logger?` | `{ level?, max_lines? }`                      | 通信层日志级别（`ALL` / `TRACE` / `DEBUG` / `INFO` / `WARN` / `ERROR` / `FATAL` / `MARK` / `OFF`）                                                                                                                                                                   |

## 常见 `config.yml` 示例

::: code-tabs#config

@tab OneBotv11 实现端

```yaml
# Project/Impl/NapCat/config.yml
id: 01JSRMV07VY3B4H227FYWEMKM9
name: OneBotv11
server:
  type: ws-reverse # 可选 ws（正向连接协议端，path 填 ws:// URL）或 ws-reverse（反向监听端口，上游需带 X-Self-Id 请求头）
  path: 2536 # ws-reverse 支持 1-65535 整数端口或 host:port 字符串；ws 为 ws://localhost:2536 等 URL
  access_token: "" # 可选：Bearer 鉴权令牌（亦支持写在顶层 access_token）
philia:
  name: Philia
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
server: http://127.0.0.1:3000 # Milky 服务端根 URL 字符串（或 { url, access_token } 对象）
access_token: "" # 可选：TS 与 philia-rs 均支持在顶层或 server.access_token 配置 Bearer 鉴权令牌
philia:
  name: Philia
  type: Socket
  role: Server
  path: Philia
```

@tab 插件应用端

```yaml
# Project/App/BotApp/config.yml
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
    - Impl/NapCat # 工作区已有项目简写（TS 与 Rust 双端通用；亦支持相对路径 ../../Impl/NapCat/Philia、file://、unix://、tcp:// 或 WebSocket）
```

@tab OneBotv11 应用端

```yaml
# Project/App/OB11Bridge/config.yml
id: 01JSRP00000000000000000002
name: OneBotv11
server:
  type: ws # 正向 WS：作为 OneBot v11 服务端监听端口供下游连接（若下游为反向 WS 应用端服务器，设为 ws-reverse 并填写 ws:// 地址）
  path: 2537
philia:
  name: Philia
  type: Socket
  role: Client
  path:
    - Impl/Milky
```

:::
