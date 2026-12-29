---
title: 跨语言互通与兼容性 (TS / Rust)
icon: code
order: 10
category:
  - 开发指南
---

官方 TypeScript 实现（[`TRSSo/Philia`](https://github.com/TRSSo/Philia)）与 Rust 实现（[`TRSSo/philia-rs`](https://github.com/TRSSo/philia-rs)）共享同一套线协议（wire format）、插件目录（`plugin/` 与 `plugins/`）及 `Project/` 工作区规范，支持「TS 实现端 ↔ Rust 应用端」与「Rust 实现端 ↔ TS 应用端」任意组合部署。本页汇总跨语言对接时的底层帧细节、错误处理、结构字段兼容及配置对齐规范。

## 线协议、握手与编解码对齐

1. **首帧元信息握手（`MetaInfo`）**：
   - 连接建立后双方立即互发首条元信息帧：`{ id, name, version: 1, encode, verify }`，固定使用 **`JSON` 编码 + 4 字节大端 `CRC32`（IEEE 多项式）前缀**。
   - 在 Socket 流上，该握手包外层带有 4 字节 `UInt32BE` 长度前缀；在 WebSocket 上直接作为单条 Binary Message 发送（无 4 字节长度头）。
   - `version` 必须严格相等（当前为 `1`），且握手必须在 `send` 超时（默认 5 秒）内完成。
2. **分方向非对称编码/校验协商**：
   - 发送方向取 `local` 列表中首个存在于 `remote` 的算法，接收方向取 `remote` 列表中首个存在于 `local` 的算法。
   - TS 与 Rust 互通时，`encode` 自动收敛至双方最高优先级的 **`MsgPack`**（TS 使用 `msgpackr`，Rust 使用 `rmp_serde::to_vec_named` 按具名字段 Map 编码并省略 `None` 可选字段）。
   - 若一端开启压缩优先（如 WebSocket 默认 `compress: true`，`verify` 首位为 `ZSTD`），另一端未开启（`verify` 首位为 `None`），两个方向会合法协商出非对称的 `verify` 算法（一侧发送 `ZSTD`，另一侧发送 `None`），两端均按方向独立维护编解码器。
3. **二进制数据跨语言传递规范**：
   - 跨 TS/RS 调用或推送媒体数据时，规范二进制表示格式为 **`base64://<Base64字符串>`**（或使用 `url` / 同机可读 `path`）。
   - 为兼顾同语言直接传字节流的习惯，两端均内置了自动桥接：Rust `FlexibleValue` 在解码 `MsgPack` 二进制帧（`bin`）或 JSON `{ type: "Buffer", data: [...] }` 对象时会自动转换为 `base64://...` 字符串；TypeScript `toBuffer` / `toBase64Uri` 也同时接受 `Buffer`、`Uint8Array`、JSON Buffer 对象与 `base64://` 字符串。

## 传输层分帧与操作系统路径矩阵

### Socket 4GB 分片与粘包排空

两端均采用 `4 字节 UInt32BE 长度 n + n 字节负载` 分帧：当单包字节数 `>= 4294967295 (0xFFFFFFFF)` 时拆分为一个或多个长度头为 `0xFFFFFFFF` 的满载分片加末尾 `< 4294967295` 的终止分片（恰为整数倍时追加长度为 `0` 的空终止帧），并在完成首帧握手后立即排空同一批次 `read` 缓冲区内紧随到达的业务帧。

### 本地 Socket 全平台跨语言互通矩阵

| 操作系统        | TypeScript (`Philia`) 本地路径行为                                                 | Rust (`philia-rs`) 本地路径行为                                                    | 跨 TS ↔ RS 互通能力                                                                                           |
| --------------- | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| **Linux**       | 默认抽象命名空间 UDS（`\0<绝对路径>`）；显式 `unix://<路径>` 使用文件系统 UDS      | 默认抽象命名空间 UDS（`\0<绝对路径>`）；显式 `unix://<路径>` 使用文件系统 UDS      | **原生直接互通**（默认 `\0` 抽象套接字无残留文件；`unix://` 自动建父目录并清理残留 `S_IFSOCK` 套接字）        |
| **Windows**     | 命名管道（`\\?\pipe\<绝对路径>`，亦保留显式 `\\?\pipe\...` 与 `\\.\pipe\...`）     | 命名管道（`\\?\pipe\<绝对路径>`，亦保留显式 `\\?\pipe\...` 与 `\\.\pipe\...`）     | **原生直接互通**（亦完整解析 `file:///C:/...` 驱动器路径与 `%20` 转义）                                       |
| **macOS / BSD** | 文件系统路径 UDS（自动创建父目录，监听前安全清理残留 `S_IFSOCK` 文件，关闭时移除） | 文件系统路径 UDS（自动创建父目录，监听前安全清理残留 `S_IFSOCK` 文件，关闭时移除） | **原生直接互通**（若深层目录超过 macOS `SUN_LEN` 104 字节上限，可改用短路径如 `unix:///tmp/...` 或 `tcp://`） |

- **工作区路径简写与 URI 前缀**：两端的 `Socket` `Client` 均支持工作区项目简写（如 `Impl/NapCat`、`App/BotApp`，自动读取目标 `config.yml` 中的自定义 `philia.path` 或默认 `Philia`）、相对路径（`./`、`../`）、`file://` URI、`unix://` URI 以及 `tcp://` 地址。
- **TCP 地址（跨主机及全平台通用）**：两端均支持 `tcp://host:port`、`tcp://[ipv6]:port` 与省略主机名的通配地址 `tcp://:port`（服务端监听全网卡、客户端连接 `127.0.0.1`）。
- **WebSocket 服务端监听**：TS `WebSocket.Server` 支持独立端口（默认监听全网卡）、复用已有 `http.Server` 及 `noServer` 手动升级；Rust `WsServer` 基于 `TcpListener` 监听，`config.yml` 中 `philia.path` 填纯数字端口时默认绑定 `127.0.0.1:<port>`，填 `"0.0.0.0:<port>"` 字符串时可监听全网卡。
- **HTTP 单向调用、鉴权与 `202` 触发条件**：
  - TS 支持在 Socket/WebSocket 服务端项目下通过 `philia.http`（`{ host?, port, path?, access_token? }`）附加开启 HTTP 服务；Rust 同时支持 `philia.http` 附加监听与独立 `philia.type: Http`（`Client` / `Server`）。
  - 两端 HTTP RPC 服务端均内置可选 **`access_token`** 鉴权（校验 `Authorization: Bearer <token>` 请求头或 `?access_token=<token>` 查询参数，未通过返回 `401`）与可选 **`path`** 路由前缀（前缀外请求返回 `404`），并支持 `GET` 请求通过 `Accept: application/vnd.msgpack` 协商 MsgPack 响应。
  - 当客户端携带 `?id=<调用ID>&async` 时：TS 中任何返回 `Promise` 的异步处理器都会先发出 `code: 2`（HTTP 立即响应 `202 Accepted`）；Rust `HandleMap` 默认启用 `200ms` 异步确认阈值（`DEFAULT_ASYNC_THRESHOLD = 200ms`，亦可通过 `philia.opts.emit_async_ack: true` 或 `set_always_ack(true)` 设为立即确认），耗时超过阈值或开启始终确认时自动响应 `202 Accepted`。

## RPC 队列、错误、心跳与重连

- **单槽发送队列与 `code: 2` 释放**：每个会话使用单 `inFlight` 槽位 + FIFO 队列串行发送请求；收到 `code: 1`（响应）、`code: 3`（错误）或 `code: 2`（正在执行确认）后立即释放 `inFlight` 并发出下一条请求。
- **空参数与空返回值序列化**：请求无参数（含 HTTP 空 `POST` 请求体）或响应无返回值时，线协议省略 `data` 字段（TS 解码为 `undefined`，Rust 解码为 `Value::Null`；Rust 处理器返回 `Ok(Value::Null)` 时同样在帧中省略 `data`）。
- **错误、心跳与内置方法**：
  - 未注册方法统一返回 `code: 3`、`data.name: "NotFoundError"`（HTTP 映射为 `404` 空响应体）。
  - 编码失败在本地直接拒绝（TS 为 `code: "RPC_ENCODE_ERROR"`，Rust 为 `EncodeError`），不会断开连接或触发超时重发。
  - **双向心跳保活**：TS 与 Rust 均按 `timeout.idle`（默认 300 秒）主动发起 `heartbeat` 保活请求，并由内置 `heartbeat` 处理器自动应答。
  - `getHandleList` 返回包含内置处理器（`heartbeat`、`getHandleList`、`default`）在内的方法名数组。
- **断线重连与启动顺序**：
  - 连接断开时，挂起中的请求立即以 `RPC_DISCONNECTED` 拒绝，会话世代递增并清空去重缓存；自动重连采用 `+send`（默认每次 `+5s`：`5s → 10s → 15s`）线性退避，重连成功后重置延迟且**不重放**断线前的旧请求（在 TS 中可通过 `philia.opts.reconnect: false` 关闭自动重连）。
  - **启动顺序提示**：TS `Philia.Project` 作为 `Client` 启动时默认在后台异步连接并自动重连；Rust `PhiliaRpcHost` 与 `philia-rs-app-template` 作为 `Client` 在首次 `start()` 时会校验初始握手（连接建立后运行期断线由后台监督器自动重连并重订阅 `receiveEvent`）。因此联调 Rust `role: Client` 时，建议**先启动 `role: Server` 一端**。

## 应用协议字段兼容性与自动规范化

两端在协议层均实现了双向兼容规范化（TS `normalizeEvent` 与 Rust `PhiliaEvent` / `parse_message_segments`）：

| 协议位置                                  | TypeScript (`Philia`) 行为                                                               | Rust (`philia-rs`) 行为                                                                    | 跨语言互通说明                                                                            |
| ----------------------------------------- | ---------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------- |
| `sendMsg.data` 与 `Forward.message`       | 支持 `"文本"`、单个 `MessageSegment` 或 `MessageSegment[]`                               | `parse_message_segments` 同样兼容 `"文本"`、单个 `MessageSegment` 或 `MessageSegment[]`    | 线协议推荐传标准数组 `[{ type: "text", data: "..." }]`，简写形式在双端均可正常解析        |
| 群事件 `user` / `member` 与 `card`        | `normalizeEvent` 自动将 `member` 合并进 `user`，并确保群事件 `user.card` 必为字符串      | `PhiliaEvent` 双向同步 `member` 与 `user` 扩展属性（`card`、`role`、`title`、`mute_time`） | TS 插件可直接读取 `event.user.card`；Rust 插件可读取 `event.member` 或 `event.user.extra` |
| 消息表情回应通知（`*_message_reaction*`） | `normalizeEvent` 兼容 `data` 与 `reaction`、`message_id` 与 `mid`，默认补 `type: "face"` | `PhiliaEvent` 规范序列化为 `data`（反序列化同时兼容 `data` 与 `reaction` 别名）            | 双端统一通过 `event.data` 与 `event.message_id` 访问表情回应数据                          |
| 合并转发节点 `Forward.user` / `group`     | 类型为 `Partial<User>` / `Partial<Group>`                                                | 类型为 `Option<UserInfo>` / `Option<GroupInfo>`，存在时需提供 `id` 与 `name`               | 构造转发节点 `user` 或 `group` 时请提供字符串 `id` 与 `name`                              |
| 事件与回执时间戳 `time`                   | `normalizeEvent` 与 OneBotv11 转换器自动兼容数值秒、浮点秒（向下取整）与数字字符串       | `deserialize_unix_timestamp` 自动兼容整数秒、浮点秒（向下取整为 `i64`）与数字字符串        | `node . tty` 与 `philia-rs tty` 均可直接与对端应用插件无损联调                            |
| `is_self` / `is_self_target`              | 可选字面量 `true`                                                                        | `Option<bool>`（可能序列化为 `true` 或 `false`）                                           | 统一使用 `event.is_self === true` 判真，避免使用 `'is_self' in event`                     |
| `getFile` 返回结构                        | Milky / OneBotv11 / TTY 均返回完整 `{ type: "file", name, data, ... }`                   | `FileSegment` 反序列化兼容带或不带外层 `type` 标签                                         | 按 `res.data`（`"url"` 或 `"binary"`）读取 `res.url` / `res.binary`                       |

## CLI、环境变量与 `config.yml` 对齐

| 维度                            | TypeScript (`TRSSo/Philia`)                                                                                                                                                                                                                        | Rust (`TRSSo/philia-rs` / `philia-rs-app-template`)                                                                                                                        |
| ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **可执行程序与核心命令**        | `node . <tui\|run\|tty\|help>`                                                                                                                                                                                                                     | `philia-rs <tui\|run\|start\|stop\|plugin\|list\|check\|tty>`；应用模板为 `philia-rs-app-template [-c <config>] <init\|check\|run\|plugins>`                               |
| **插件目录与托管环境变量**      | 同时自动扫描 `plugin/` 与 `plugins/`（`Cargo.toml` 优先于可选 `lib/app.js` 桥接层）；启动 Rust 子进程时注入 `PHILIA_MANAGER_HOSTED=1` 与 `PHILIA_CONFIG`                                                                                           | 同时自动扫描 `plugin/` 与 `plugins/`；检测 `PHILIA_MANAGER_HOSTED=1`（或 `PHILIA_MANAGED=1`）时由外层宿主接管 `<dir>/Manager` 套接字，独立运行时自动绑定 `<dir>/Manager`   |
| **日志控制与环境变量**          | 基于 `log4js`，通过 `config.yml` 的 `logger.level` / `manager.logger.level` 配置并落盘 `Log/*.zst`，同时采集 Rust 子进程 ANSI 脱色后的分级日志                                                                                                     | 基于 `tracing`，终端输出优先读取 **`PHILIA_LOG`**，其次 **`RUST_LOG`**（默认 `info`）；`manager.logger` 维护环形日志缓冲并通过 `<dir>/Manager` 暴露 `getLog` / `followLog` |
| **实例配置 `name` 与 `plugin`** | 同时支持 `name: <插件名>` 以及 `name: <实例名>` + `plugin: <插件名>`                                                                                                                                                                               | `philia-rs tui` 创建插件实例时写入 `name: <实例名>` + `plugin: <插件名>`，与 `node . tui` / `node . run` 双向兼容                                                          |
| **Milky `config.yml`**          | `server` 支持 URL 字符串或 `{ url, access_token }` 对象，顶层亦支持 `access_token`（HTTP 与 `/event` WS 均附带 `Authorization: Bearer`）                                                                                                           | 与 TypeScript 完全一致（同时支持字符串或 `{ url, access_token }` 对象及顶层 `access_token`）                                                                               |
| **OneBotv11 `config.yml`**      | 严格遵循 `11.onebot.dev` 正反向定义：`Impl/OneBotv11` 中 `ws` 连接上游 `ws://`、`ws-reverse` 监听端口；`App/OneBotv11` 中 `ws` 监听端口提供 OneBotv11 服务、`ws-reverse` 附带 `X-Self-Id` 与 `X-Client-Role: Universal` 反向连接下游应用端 `ws://` | 与 TypeScript 完全一致（含 `X-Self-Id` / `X-Client-Role` 反向握手请求头与顶层 `access_token`）                                                                             |
