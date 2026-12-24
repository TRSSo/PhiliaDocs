---
title: HTTP 协议
icon: code
order: 4
category:
  - 开发指南
  - 通信协议
---

HTTP 用于只需要单向请求 API 的情况，可挂载在服务端 `philia.http` 配置（`{ host?, port, path?, access_token? }`）下作为附加接口；在 Rust `philia-rs` 中还支持将 `philia.type` 直接设为 `Http` 独立作为客户端或服务端使用。

::: important

- HTTP 协议仅可单向请求服务端，请勿调用需反向请求客户端的 API，如：接收事件（`receiveEvent`）。
- 官方 TypeScript 与 Rust 实现的 HTTP RPC 服务端均内置可选的 **`access_token` 鉴权**与 **`path` 路由前缀**；跨网络或公网暴露时请务必配置强 `access_token` 并在反向代理层启用 TLS。
  :::

## 请求格式

请求的 API 名作为请求路径（配置了 `http.path` 前缀时为 `<path>/<API名>`，如 `POST /rpc/sendMsg` 或 `GET /getVersion`）：

- 不需要请求参数的 API 可用 `GET` 方法（或发送空请求体的 `POST`），携带参数的 API 使用 `POST` 方法；其他 HTTP 方法返回 `405 Method Not Allowed`。
- 请求与响应支持的编码格式为：[JSON](https://json.org) 和 [MsgPack](https://msgpack.org)，默认使用 `JSON`。
- 使用 MsgPack 时，可在请求中携带 `Content-Type: application/vnd.msgpack`（用于 `POST` 请求体及响应编码）或 `Accept: application/vnd.msgpack`（用于 `GET` 请求协商 MsgPack 响应）；服务端按大小写不敏感匹配媒体类型，并兼容附带 `; charset=...` 等媒体类型参数。
- 配置了 `access_token` 时，客户端需携带请求头 `Authorization: Bearer <access_token>`（或在 URL 查询参数中携带 `?access_token=<access_token>`），鉴权失败将返回 `401 Unauthorized`。

### 请求 URL 参数

- `id` 请求标识符：可选的非空字符串。用于在同一个服务实例上等待或查询同一次调用；不同调用必须使用不同的 `id`，即使方法名不同。
- `async` 异步处理：若存在此参数，并且服务端对该 API 发出 [正在执行](../call.md#_2-正在执行)（`code: 2`）确认，则立即响应 `202 Accepted`（无响应体）；若该 API 在确认阈值前直接完成并返回 [响应](../call.md#_1-响应)，则直接响应 `200 OK` 与结果（在 TypeScript 中返回 `Promise` 的处理器会自动触发 `202`；在 Rust 中 `HandleMap` 默认超过 `200ms` 阈值或开启 `set_always_ack(true)` / `philia.opts.emit_async_ack: true` 时触发 `202`）。主要适用于：
  1. 只需要触发执行，不需要等待返回值。
  2. API 处理耗时较长，为防止中间代理或连接超时断开丢失结果，配合 `id` 参数轮询获取最终结果。
- `access_token` 访问令牌：可选字符串。在不便设置 `Authorization` 请求头的调用场景下作为 Bearer 鉴权的查询参数回退方式。

### 同一 ID 重试与轮询

- 首次提交可以用 `POST /方法名?id=调用ID&async` 并携带参数。若收到 `202`，后续可以用 `GET /方法名?id=调用ID&async` 非阻塞轮询，或去掉 `async` 参数挂起等待同一个正在执行的任务完成（多个并发轮询请求共享同一个底层执行任务，不会重复触发方法调用）。若首次提交直接返回最终结果，则无需轮询。
- HTTP 连接断开不会取消服务端已经开始处理的调用。只要仍是同一个服务实例，且原任务仍在处理或结果尚未过期，用原 `id` 重试不会执行第二次。
- 成功或失败的结果从处理完成起默认缓存 5 分钟（`idle`）。缓存过期、服务重启，或请求被负载均衡转发到其他实例后，服务端会把同一个 `id` 当作新调用；请勿在这些情况下对有副作用的操作继续盲目轮询。

详情见 [调用协议的断线与重连说明](../call.md#断线与重连)。

## 响应状态码

| 状态码 | 含义                                                                            |
| ------ | ------------------------------------------------------------------------------- |
| `200`  | 正常响应，响应体为编码后的返回值（无返回值时响应体为空）                        |
| `202`  | 已接受异步处理，任务仍在执行中（响应体为空）                                    |
| `400`  | 请求 URL、解压或请求体解码错误                                                  |
| `401`  | 未提供或提供了错误的 `access_token`（`Authorization: Bearer` 或查询参数不匹配） |
| `404`  | 请求路径不在配置的 `http.path` 前缀下，或请求的 API 方法不存在（响应体为空）    |
| `405`  | 不支持的 HTTP 请求方法（仅允许 `GET` 与 `POST`）                                |
| `500`  | API 内部执行或响应编码错误（响应体包含 `{ name, message, error? }`）            |

响应编码格式与请求协商结果一致（请求头 `Content-Type` 或 `Accept` 指定 `application/vnd.msgpack` 时响应为 MsgPack，否则默认 JSON）。

## 压缩格式

POST 请求体压缩需携带请求头：[Content-Encoding](https://developer.mozilla.org/zh-CN/docs/Web/HTTP/Reference/Headers/Content-Encoding)（官方 TypeScript 与 Rust 实现均支持 `zstd` 与 `gzip`）。

::: important
协议不强制所有第三方实现支持压缩，客户端可先检查服务端响应头中的 `Accept-Encoding`（官方实现固定返回 `zstd, gzip`）确认其支持的压缩算法。
:::

服务端响应压缩按客户端请求头中的 `Content-Encoding` 与 `Accept-Encoding` 顺序依次匹配服务端支持的压缩算法；命中时压缩响应体并写入响应头 `Content-Encoding`，未命中时保持明文传输。
