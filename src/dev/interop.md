---
title: 跨语言互通与兼容性 (TS / Rust)
icon: code
order: 10
category:
  - 开发指南
---

官方 TypeScript 实现（[`TRSSo/Philia`](https://github.com/TRSSo/Philia)）与 Rust 实现（[`TRSSo/philia-rs`](https://github.com/TRSSo/philia-rs)）共享同一套线协议（wire format）与 `Project/` 工作区规范，支持「TS 实现端 ↔ Rust 应用端」与「Rust 实现端 ↔ TS 应用端」任意组合部署。本页汇总跨语言对接时的底层帧细节、错误处理、结构字段差异及配置对齐规范。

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
   - TypeScript 同语言内部在 `MsgPack` / `V8Serializer` 下可直接传递 `Buffer`，但 Rust 端 `philia-connect` 与 `philia-protocol` 以 JSON 兼容模型反序列化消息负载（例如 `FileSegment.binary`、`SelfInfo.avatar` 以及 `uploadCacheFile` 的 `file` 参数均为字符串类型）。
   - **跨 TS/RS 调用或推送媒体数据时，二进制内容必须编码为 `base64://<Base64字符串>`**（或改用 `url` / 同机可读 `path`），请勿直接发送原始 `Buffer`。

## 传输层分帧与操作系统路径矩阵

### Socket 4GB 分片与粘包排空

两端均采用 `4 字节 UInt32BE 长度 n + n 字节负载` 分帧：当单包字节数 `>= 4294967295 (0xFFFFFFFF)` 时拆分为一个或多个长度头为 `0xFFFFFFFF` 的满载分片加末尾 `< 4294967295` 的终止分片（恰为整数倍时追加长度为 `0` 的空终止帧），并在完成首帧握手后立即排空同一批次 `read` 缓冲区内紧随到达的业务帧。

### 本地 Socket 跨语言路径差异

| 操作系统        | TypeScript (`Philia`) 本地路径行为       | Rust (`philia-rs`) 本地路径行为                    | 跨 TS ↔ RS 互通建议                                                  |
| --------------- | ---------------------------------------- | -------------------------------------------------- | -------------------------------------------------------------------- |
| **Linux**       | 抽象命名空间 UDS（`\0<绝对路径>`）       | 文件系统路径 UDS（`<路径>`，绑定前自动清理旧文件） | **不可共用本地路径**，请改用 `tcp://127.0.0.1:<端口>` 或 `WebSocket` |
| **Windows**     | 命名管道（`\\?\pipe\<绝对路径>`）        | 不支持本地 UDS / Named Pipe                        | **必须使用** `tcp://127.0.0.1:<端口>` 或 `WebSocket`                 |
| **macOS / BSD** | 文件系统路径 UDS（不自动删除残留旧文件） | 文件系统路径 UDS（启动与关闭时自动清理套接字文件） | 可共用路径（需注意 macOS `SUN_LEN` 104 字节上限），或使用 `tcp://`   |

- **TCP 地址（全平台跨语言推荐）**：两端均支持 `tcp://host:port`、`tcp://[ipv6]:port` 与省略主机名的通配地址 `tcp://:port`（服务端监听全网卡、客户端连接 `127.0.0.1`）。
- **WebSocket 服务端监听差异**：TS `WebSocket.Server` 支持独立端口（默认监听全网卡）、复用已有 `http.Server` 及 `noServer` 手动升级；Rust `WsServer` 为独立 `TcpListener` 监听（`PhiliaRpcHost` 传入纯数字端口时默认绑定 `127.0.0.1:<port>`，如需监听全网卡可在自定义代码中传入 `"0.0.0.0:<port>"`）。
- **HTTP 单向调用与 `202` 触发条件**：
  - TS 仅支持在 Socket/WebSocket 项目下通过 `philia.http` 附加开启 HTTP 服务；Rust 同时支持 `philia.http` 附加监听与独立 `philia.type: Http`（`Client` / `Server`）。两端 HTTP RPC 层均不内置 `access_token` / `401` 鉴权，如需公网暴露请配合反向代理鉴权。
  - 当客户端携带 `?id=<调用ID>&async` 时：TS 中任何返回 `Promise` 的异步处理器都会先发出 `code: 2`（HTTP 立即响应 `202 Accepted`）；Rust 中所有处理器均为异步 Future，默认等待完成后直接返回 `200 OK`，仅在 `HandleMap` 显式开启 `set_always_ack(true)` 或 `with_async_threshold(duration)` 超时阈值后才返回 `202 Accepted`。

## RPC 队列、错误、重连与启动顺序

- **单槽发送队列与 `code: 2` 释放**：每个会话使用单 `inFlight` 槽位 + FIFO 队列串行发送请求；收到 `code: 1`（响应）、`code: 3`（错误）或 `code: 2`（正在执行确认）后立即释放 `inFlight` 并发出下一条请求。
- **空返回值序列化**：请求无参数或响应无返回值时，线协议省略 `data` 字段（TS 解码为 `undefined`，Rust 解码为 `Value::Null`；Rust 处理器返回 `Ok(Value::Null)` 时同样在帧中省略 `data`）。
- **错误与内置方法**：
  - 未注册方法统一返回 `code: 3`、`data.name: "NotFoundError"`（HTTP 映射为 `404` 空响应体）。
  - 编码失败在本地直接拒绝（TS 为 `code: "RPC_ENCODE_ERROR"`，Rust 为 `EncodeError`），不会断开连接或触发超时重发。
  - 心跳：TS 在 Socket 空闲超时或 WebSocket 定时周期（`idle = 300s`）主动发起 `heartbeat` 请求；Rust 内置 `heartbeat` 处理器自动应答，但不主动发起空闲心跳定时器。
  - `getHandleList` 返回包含内置处理器（`heartbeat`、`getHandleList`、`default`）在内的方法名数组。
- **断线重连与启动顺序注意事项**：
  - 连接断开时，挂起中的请求立即以 `RPC_DISCONNECTED` 拒绝，会话世代递增并清空去重缓存；自动重连采用 `+send`（默认每次 `+5s`：`5s → 10s → 15s`）线性退避，重连成功后重置延迟且**不重放**断线前的旧请求。
  - **启动顺序差异**：TS `Philia.Project` 作为 `Client` 启动时默认在后台异步连接并自动重连（对端未就绪不会导致启动失败）；而 Rust `PhiliaRpcHost`、`PhiliaRpcClientConn` 与 `philia-rs-app-template` 作为 `Client` 启动时执行单次握手校验，若对端 `Server` 尚未监听会立即报错并执行启动回滚。跨语言联调时，**请先启动 `role: Server` 一端，再启动 Rust `role: Client` 一端**（或将长驻的 Rust 端设为 `role: Server`、TS 端设为 `role: Client`）。

## 应用协议字段可选性与兼容性注意点

在跨 TS/RS 收发事件与调用 API 时，请注意以下类型约束差异：

| 协议位置                                   | TypeScript (`Philia`) 行为                                               | Rust (`philia-rs`) 强类型约束                                                                        | 跨语言兼容写法                                                                                                                                           |
| ------------------------------------------ | ------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `sendMsg.data` 与 `Forward.message`        | 发送时支持 `"文本"`、单个 `MessageSegment` 或数组简写                    | `dispatch_api_call` 严格反序列化为 `Vec<MessageSegment>`                                             | 向 Rust 实现端发送消息时统一传消息段数组 `[{ type: "text", data: "..." }]`                                                                               |
| 群事件 `user` / `member` 与 `card`         | `event.user` 为 `GroupMember`（含必填 `card: string`），无 `member` 字段 | `event.user` 为 `UserInfo`（额外字段收入 `extra`），另设可选 `event.member: Option<GroupMemberInfo>` | TS 侧读取群名片使用 `event.user.card \|\| event.user.name`；Rust 侧优先读 `event.member`，缺失时回退 `event.user.extra.get("card")` 或 `event.user.name` |
| 消息表情回应通知（`*_message_reaction_*`） | 回应内容位于 `event.data`（`{ type: "face", id }`）                      | `PhiliaEvent` 字段名为 `event.reaction`                                                              | 跨语言消费表情回应通知时同时兼容读取 `data` 与 `reaction`                                                                                                |
| 合并转发节点 `Forward.user` / `group`      | 类型为 `Partial<User>` / `Partial<Group>`                                | 类型为 `Option<UserInfo>` / `Option<GroupInfo>`，存在时**必填 `id` 与 `name`**                       | 构造转发节点 `user` 或 `group` 时始终提供非空字符串 `id` 与 `name`                                                                                       |
| 事件与回执时间戳 `time`                    | `number`（部分调试代码如 `node . tty` 会产生浮点秒 `Date.now() / 1e3`）  | `i64`（严格要求 64 位整数秒，传入浮点数会反序列化失败）                                              | 自定义实现端推送事件时务必使用整数秒 `Math.floor(Date.now() / 1000)`                                                                                     |
| `is_self` / `is_self_target`               | 可选字面量 `true`                                                        | `Option<bool>`（可能序列化为 `true` 或 `false`）                                                     | 统一使用 `event.is_self === true` 判真，避免使用 `'is_self' in event`                                                                                    |
| `getFile` 返回结构                         | `BinaryFile \| URLFile`（含 `type`）                                     | `FileSegment`（结构体本身不含外层 `type` 标签）                                                      | 按 `res.data`（`"url"` 或 `"binary"`）读取 `res.url` / `res.binary`                                                                                      |

## CLI、环境变量与 `config.yml` 对齐

| 维度                                        | TypeScript (`TRSSo/Philia`)                                                                                                                                                                      | Rust (`TRSSo/philia-rs` / `philia-rs-app-template`)                                                                                                                                                         |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **可执行程序名**                            | `node . <tui\|run\|tty\|help>`                                                                                                                                                                   | `philia-rs <check\|list\|run\|tty>`（注：`philia-rs --help` 的 Usage 标题显示命令名为 `philia`，实际编译与发布二进制文件名为 `philia-rs`）；应用模板为 `philia-rs-app-template <init\|check\|run\|plugins>` |
| **日志控制与环境变量**                      | 基于 `log4js`，通过 `config.yml` 的 `logger.level` / `manager.logger.level` 配置，并自动落盘至 `Log/`（含 `.zst` 归档）                                                                          | 基于 `tracing`，终端输出由环境变量 **`RUST_LOG`** 控制（如 `RUST_LOG=debug`，`philia-rs-app-template` 默认 `info`）；`manager.logger` 控制内存环形日志缓冲                                                  |
| **`philia.name` 与 Socket `Client` `path`** | `run` 启动前会 `chdir` 至项目目录；`philia.name` 应保持 `"Philia"`。`Socket` `Client` `path` 中裸字符串（如 `"Impl/NapCat"`）按 `<根>/Project/<项>/Philia` 解析，文件系统路径须加 `file://` 前缀 | `philia-rs run` 不改变当前工作目录，相对路径按执行命令时的当前目录解析；`philia-rs-app-template` 按 `config.yml` 所在目录解析相对路径与 `file://` 路径。跨语言推荐使用 `tcp://` 或 `ws://`                  |
| **Milky `config.yml`**                      | `server` 为 URL 字符串（如 `http://127.0.0.1:3000`）                                                                                                                                             | `server` 为 URL 字符串，顶层可选 `access_token`（HTTP 与 `/event` WS 均发送 `Authorization: Bearer`）                                                                                                       |
| **OneBotv11 `config.yml`**                  | `server.type` 为 `ws`（`path` 为 URL 字符串）或 `ws-reverse`（`path` 为 `1..=65535` 整数端口；实现端要求上游携带 `X-Self-Id` 请求头）                                                            | 与 TypeScript 完全一致                                                                                                                                                                                      |
