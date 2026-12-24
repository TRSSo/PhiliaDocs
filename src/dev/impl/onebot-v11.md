---
title: OneBot v11 实现端
icon: code
order: 2
category:
  - 开发指南
  - 应用协议
  - 实现端
---

内置 OneBot v11 实现端（TypeScript 位于 `src/protocol/onebot/v11/impl`，Rust 位于 `philia-onebot::impl_side`）用于对接 NapCat、Lagrange.OneBot、LLOneBot 等支持 OneBot v11 标准的协议端，并将其向上暴露为标准 Philia RPC 服务（或客户端）。

## 连接模式与鉴权

支持两种 WebSocket 对接方式（在 `config.yml` 的 `server.type` 中配置）：

- **反向 WebSocket（`ws-reverse`）**：Philia 监听指定整数端口（`1`–`65535`，`server.path` 必须为数字端口号），等待上游 OneBot v11 协议端主动连接。上游协议端在握手请求头中**必须携带 `X-Self-Id`**（缺失或同一 `X-Self-Id` 已在线时连接会被拒绝断开）。
- **正向 WebSocket（`ws`）**：Philia 作为客户端主动连接上游协议端的 `ws://` 或 `wss://` 字符串地址。
- **Bearer 鉴权（库接口层）**：在代码中直接构造 `philia-onebot` 的 `OneBotImplServer::bind(addr, access_token)` 或 `OneBotImplWsClient::connect(url, access_token)`（或 TypeScript 向 `Impl.Client` / `Impl.Server` 传入 `ws` 选项）时，可开启 `Authorization: Bearer <access_token>`（及 `?access_token=` 查询参数）鉴权。

## 消息段与 CQ 码转换

- **消息段双向映射**：完整支持 `text`、`at`（映射为 `mention`，含 `@全体成员`）、`reply`、`image`、`record`（映射为 `voice`）、`video`、`file`、`json` / `xml` / `face` / `mface` / `dice` / `rps` / `poke` / `music` / `node` 等标准及扩展段（平台专有段保留在 `extend` 消息段中）。
- **单遍安全 CQ 码编解码**：内置单遍扫描的 CQ 码转义与反转义器，严格处理 `&amp;`、`&#91;`、`&#93;`、`&#44;`，确保包含 `&amp;#91;` 等嵌套转义文本在反转义时不会被二次误解析为控制字符。

## 事件、缓存与 API 映射

- **联系人与文件缓存**：实现端自动维护机器人自身信息、好友列表、群列表、群成员列表与接收文件元数据的本地缓存；调用 `getUserInfo`、`getGroupInfo`、`getGroupMemberInfo` 等 API 时默认优先命中缓存，传入 `refresh: true` 时强制向上游刷新。
- **事件转换**：
  - `message` / `message_sent` → Philia `message` 事件（自身发送的私聊消息自动标记 `is_self: true`）。
  - `notice` → 群成员增减（`group_member_add` / `group_member_del`）、群/私聊撤回（`group_message_recall` / `user_message_recall`）、戳一戳（`notify.poke`）、群禁言（映射为 `group_info` 全员禁言或 `group_member_info` 成员 `mute_time` 变更）、管理员变更、群名片/头衔变更、精华消息（`essence`）、文件上传及表情回应通知。
  - `request` → `user_add`、`group_add`、`group_invite` 请求事件，可通过 `setRequest` 直接审批。
  - `meta_event` → `lifecycle.disable` 转换为 `bot_offline` 下线通知；心跳事件静默保活；未受支持的未知通知或元事件会明确记录可诊断错误日志而不会静默吞掉异常。
