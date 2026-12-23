---
title: HTTP 协议
icon: code
order: 4
category:
  - 开发指南
  - 通信协议
---

HTTP 用于只需要单向请求 API 的情况，作为附加协议（可独立作为客户端使用，或挂载在服务端 `philia.http` 配置下作为附加接口）。

::: important
HTTP 协议仅可单向请求服务端，请勿调用需反向请求客户端的 API，如：接收事件（`receiveEvent`）。
:::

## 请求格式

请求的 API 名作为请求路径（如 `POST /sendMsg` 或 `GET /getVersion`）：

- 不需要请求参数的 API 可用 `GET` 方法，携带参数的 API 使用 `POST` 方法；其他 HTTP 方法返回 `405 Method Not Allowed`。
- 请求与响应支持的编码格式为：[JSON](https://json.org) 和 [MsgPack](https://msgpack.org)，默认使用 `JSON`。
- 使用 MsgPack 时需携带请求头：`Content-Type: application/vnd.msgpack`（服务端按大小写不敏感匹配媒体类型，并兼容附带 `; charset=...` 等媒体类型参数）。
- 若服务端配置了 `access_token`，客户端需在请求头携带 `Authorization: Bearer <access_token>`。

### 请求 URL 参数

- `id` 请求标识符：可选的非空字符串。用于在同一个服务实例上等待或查询同一次调用；不同调用必须使用不同的 `id`，即使方法名不同。
- `async` 异步处理：若存在此参数，并且该 API 会返回 [正在执行](../call.md#_2-正在执行)，则提交异步处理并立即响应 `202 Accepted`（无响应体）；若该 API 直接同步返回 [响应](../call.md#_1-响应)，则仍直接响应 `200 OK` 与结果。主要适用于：
  1. 只需要触发执行，不需要等待返回值。
  2. API 处理耗时较长，为防止中间代理或连接超时断开丢失结果，配合 `id` 参数轮询获取最终结果。

### 同一 ID 重试与轮询

- 首次提交可以用 `POST /方法名?id=调用ID&async` 并携带参数。若收到 `202`，后续可以用 `GET /方法名?id=调用ID&async` 非阻塞轮询，或去掉 `async` 参数挂起等待同一个正在执行的任务完成（多个并发轮询请求共享同一个底层执行任务，不会重复触发方法调用）。若首次提交直接返回最终结果，则无需轮询。
- HTTP 连接断开不会取消服务端已经开始处理的调用。只要仍是同一个服务实例，且原任务仍在处理或结果尚未过期，用原 `id` 重试不会执行第二次。
- 成功或失败的结果从处理完成起默认缓存 5 分钟（`idle`）。缓存过期、服务重启，或请求被负载均衡转发到其他实例后，服务端会把同一个 `id` 当作新调用；请勿在这些情况下对有副作用的操作继续盲目轮询。

详情见 [调用协议的断线与重连说明](../call.md#断线与重连)。

## 响应状态码

| 状态码 | 含义                                           |
| ------ | ---------------------------------------------- |
| `200`  | 正常响应，响应体为编码后的返回值               |
| `202`  | 已接受异步处理，任务仍在执行中                 |
| `400`  | 请求体解码、解压或参数格式错误                 |
| `401`  | `access_token` 鉴权失败                        |
| `404`  | 请求的 API 方法不存在                          |
| `405`  | 不支持的 HTTP 请求方法                         |
| `500`  | API 内部执行抛出错误（响应体包含错误详情对象） |

响应编码格式与请求保持一致（请求为 `application/vnd.msgpack` 时响应同样为 MsgPack，否则默认 JSON）。

## 压缩格式

POST 请求体压缩需携带请求头：[Content-Encoding](https://developer.mozilla.org/zh-CN/docs/Web/HTTP/Reference/Headers/Content-Encoding)（官方 TypeScript 与 Rust 实现均支持 `zstd` 与 `gzip`）。

::: important
协议不强制所有第三方实现支持压缩，客户端可先检查服务端响应头中的 `Accept-Encoding` 确认其支持的压缩算法。
:::

服务端响应压缩按客户端请求头中的 `Content-Encoding` 与 `Accept-Encoding` 顺序依次匹配服务端支持的压缩算法；命中时压缩响应体并写入响应头 `Content-Encoding`，未命中时保持明文传输。
