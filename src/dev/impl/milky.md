---
title: Milky 1.3 实现端
icon: code
order: 3
category:
  - 开发指南
  - 应用协议
  - 实现端
---

内置 Milky 1.3 实现端（TypeScript 位于 `src/protocol/milky`，Rust 位于 `philia-milky`）原生对接符合 Milky 1.3 规范的协议服务端。

## 传输与鉴权机制

- **配置格式（`server` 字段）**：在 `config.yml` 中，`server` 直接填写 Milky 服务端根 URL 字符串（如 `server: http://127.0.0.1:3000`，而非嵌套对象），运行时自动规范化路径末尾斜杠。
- **HTTP API 调用**：所有动作请求通过 `POST <base_url>/api/<action>` 发送 JSON 负载，校验 HTTP 状态码及业务返回 `{ status: "ok", retcode: 0, data }`。
- **WebSocket 事件流**：连接 `<base_url>/event` 持续接收实时事件（自动将 `http://` / `https://` 映射为 `ws://` / `wss://`），断线后自动退避重连。
- **鉴权传递**：
  - **Rust（`philia-rs`）**：支持在 `config.yml` 顶层配置可选的 `access_token`，HTTP 请求与 `/event` WebSocket 握手均自动附带 `Authorization: Bearer <access_token>` 请求头。
  - **TypeScript（`Philia`）**：通过代码构造 `Milky.Impl` 传入 `access_token` 时，HTTP 请求附带 `Authorization: Bearer <access_token>`，WebSocket 连接通过 `?access_token=` 查询参数传递。

## 复合标识符编码

由于 Milky 使用场景（`friend` / `group` / `temp`）+ 会话 ID + 消息序列号（`message_seq`）定位消息，Philia Milky 实现端采用紧凑无损编码将其统一为单一字符串 ID：

- **消息 ID（`MessageID`）**：将 `1 字节场景码 + 4 字节 UInt32BE peer_id + 4 字节 UInt32BE seq`（共 9 字节）编码为 12 字符 Base64URL 字符串，支持 `getMsg`、`delMsg`、`getChatHistory`、`reply` 与精华消息等 API 直接反解定位。
- **文件 ID（`FileID`）与请求 ID（`RequestID`）**：采用场景前缀编码（如群文件与私聊文件区分路由，群通知请求支持 `group:notification_seq` 精确匹配及旧版 `request_id` 兼容回退）。

## 特性支持

- **原生 Markdown 映射**：Milky 的 `markdown` 消息段与 Philia `Text` 消息段上的 `markdown` 可选字段双向无损转换。
- **丰富扩展接口**：除完整实现好友/群/群成员查询管理、消息收发、合并转发（`forward`）、历史消息拉取外，还支持群公告列表读取/发布（支持附带图片）/删除、群文件系统操作、精华消息管理、戳一戳与消息表情回应（`reaction`）。
