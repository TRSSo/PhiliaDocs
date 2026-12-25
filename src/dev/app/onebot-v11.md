---
title: OneBot v11 应用端
icon: code
order: 2
category:
  - 开发指南
  - 应用协议
  - 应用端
---

内置 OneBot v11 应用端（TypeScript 位于 `src/protocol/onebot/v11/app` 与 `src/project/project/app/OneBotv11.ts`，Rust 位于 `philia-onebot::app`）充当协议网关：它向内作为 Philia 应用端连接任意 Philia 实现端（如 Milky 1.3、TTY 或远程 OneBot 实现端），向外提供标准 OneBot v11 WebSocket 接口。

## 连接模式

在 `Project/App/<项目名>/config.yml` 中通过 `server` 配置下游对接方式：

遵循 OneBot 11 标准（`11.onebot.dev`：提供 OneBot v11 服务的一方为实现端，消费服务的一方为应用端；Philia 的 `App/OneBotv11` 对外作为 OneBot v11 服务提供方）：

- **`ws`（正向 WebSocket —— 作为 OneBot v11 服务端监听）**：监听指定端口（`1`–`65535` 或 `host:port`），供下游 OneBot v11 应用端连入；连接建立后自动读取上游 Philia 实现端 `getSelfInfo` 并向下游推送 `meta_event`（`lifecycle.connect`）。
- **`ws-reverse`（反向 WebSocket —— 作为客户端主动连接下游应用端）**：携带 `X-Self-Id` 与 `X-Client-Role: Universal`（及可选 `Authorization: Bearer <access_token>`）主动连接下游 OneBot v11 应用框架（如 NoneBot2、Koishi、AstrBot、Yunzai 等的反向 WebSocket 监听地址 `ws://...`）。

## 支持的动作与返回码规范

下游发来的 OneBot v11 Action 请求（含 `echo` 回显字段）会被实时翻译为 Philia 标准 API 调用：

- **消息与转发**：`send_msg`、`send_private_msg`、`send_group_msg`、`delete_msg`、`get_msg`、`get_forward_msg`、`send_group_forward_msg`、`send_private_forward_msg`（支持字符串 CQ 码与数组消息段格式）。
- **账号与联系人**：`get_login_info`、`get_version_info`、`get_stranger_info`、`get_friend_list`、`delete_friend`、`send_like`。
- **群管与群扩展**：`get_group_info`、`get_group_list`、`get_group_member_info`、`get_group_member_list`、`set_group_kick`、`set_group_ban`、`set_group_whole_ban`、`set_group_admin`、`set_group_card`、`set_group_name`、`set_group_leave`、`set_group_special_title`、`set_essence_msg`、`delete_essence_msg`、戳一戳及消息表情回应（`set_msg_emoji_like`）。
- **请求审批与缓存文件**：`set_friend_add_request`、`set_group_add_request`、`get_image` / `get_record` / `get_file`、`clean_cache`。

返回状态码遵循 OneBot v11 约定：

| 状态       | `status`   | `retcode` | 说明                                    |
| ---------- | ---------- | --------- | --------------------------------------- |
| 成功       | `"ok"`     | `0`       | `data` 为转换后的 OneBot v11 响应负载   |
| 执行失败   | `"failed"` | `1400`    | 上游实现端返回错误或参数校验未通过      |
| 动作不支持 | `"failed"` | `1404`    | 请求了未实现或当前实现端不支持的 Action |
