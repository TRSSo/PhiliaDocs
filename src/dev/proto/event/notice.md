---
title: 通知事件
icon: code
order: 3
category:
  - 开发指南
  - 应用协议
  - 事件
---

通知事件（`type: "notice"`）分为继承自[用户事件基类](README.md#用户事件基类)的**用户通知**与继承自[群事件基类](README.md#群事件基类)的**群通知**。

## 信息变更与账号状态通知

### `user_info` 用户信息更改通知

::: tabs

@tab 定义

继承自[用户事件基类](README.md#用户事件基类)

| 参数名 | 类型                                                           | 描述             |
| ------ | -------------------------------------------------------------- | ---------------- |
| type   | `notice`                                                       | 事件类型         |
| scene  | `user_info`                                                    | 事件场景         |
| change | `Partial<User>`（见[用户信息](../struct/contact.md#用户信息)） | 更改后的用户字段 |

@tab 示例

```js
{
  id: "notice_10001",
  type: "notice",
  scene: "user_info",
  time: 1755404700,
  user: { id: "20002", name: "Alice" },
  change: { name: "Alice Chen", remark: "项目成员" }
}
```

:::

### `group_info` 群信息更改通知

::: tabs

@tab 定义

继承自[群事件基类](README.md#群事件基类)

| 参数名 | 类型                                                        | 描述                                                  |
| ------ | ----------------------------------------------------------- | ----------------------------------------------------- |
| type   | `notice`                                                    | 事件类型                                              |
| scene  | `group_info`                                                | 事件场景                                              |
| change | `Partial<Group>`（见[群信息](../struct/contact.md#群信息)） | 更改后的群字段（如群名、`whole_mute` 全员禁言状态等） |

@tab 示例

```js
{
  id: "notice_10002",
  type: "notice",
  scene: "group_info",
  time: 1755404710,
  user: { id: "20002", name: "Alice", card: "Alice", role: "admin" },
  group: { id: "789000", name: "开发交流群" },
  change: { name: "开发交流群", whole_mute: true }
}
```

:::

### `group_member_info` 群成员信息更改通知

::: tabs

@tab 定义

继承自[群事件基类](README.md#群事件基类)

| 参数名 | 类型                                          | 描述                                                        |
| ------ | --------------------------------------------- | ----------------------------------------------------------- |
| type   | `notice`                                      | 事件类型                                                    |
| scene  | `group_member_info`                           | 事件场景                                                    |
| target | [群成员信息](../struct/contact.md#群成员信息) | 被修改信息的目标群成员（`user` 为操作者）                   |
| change | `Partial<GroupMember>`                        | 更改后的成员字段（如 `card`、`role`、`title`、`mute_time`） |

@tab 示例

```js
{
  id: "notice_10003",
  type: "notice",
  scene: "group_member_info",
  time: 1755404720,
  user: { id: "20002", name: "Alice", card: "Alice", role: "admin" },
  group: { id: "789000", name: "开发交流群" },
  target: { id: "30003", name: "Bob", card: "Bob", role: "member" },
  change: { card: "Bob（研发）", mute_time: 1755405320 }
}
```

:::

### `bot_offline` 机器人下线通知

::: tabs

@tab 定义

继承自[用户事件基类](README.md#用户事件基类)

| 参数名 | 类型          | 描述     |
| ------ | ------------- | -------- |
| type   | `notice`      | 事件类型 |
| scene  | `bot_offline` | 事件场景 |
| reason | string        | 下线原因 |

@tab 示例

```js
{
  id: "notice_10004",
  type: "notice",
  scene: "bot_offline",
  time: 1755404730,
  user: { id: "10001", name: "PhiliaBot" },
  reason: "网络连接中断"
}
```

:::

## 消息撤回与互动通知

### `user_message_recall` 私聊撤回消息通知

::: tabs

@tab 定义

继承自[用户事件基类](README.md#用户事件基类)

| 参数名     | 类型                  | 描述                 |
| ---------- | --------------------- | -------------------- |
| type       | `notice`              | 事件类型             |
| scene      | `user_message_recall` | 事件场景             |
| message_id | string                | 被撤回的消息 ID      |
| is_self?   | `true`                | 是否由机器人自己撤回 |

@tab 示例

```js
{
  id: "notice_10005",
  type: "notice",
  scene: "user_message_recall",
  time: 1755404740,
  user: { id: "20002", name: "Alice" },
  message_id: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

:::

### `group_message_recall` 群撤回消息通知

::: tabs

@tab 定义

继承自[群事件基类](README.md#群事件基类)

| 参数名     | 类型                                      | 描述                                                 |
| ---------- | ----------------------------------------- | ---------------------------------------------------- |
| type       | `notice`                                  | 事件类型                                             |
| scene      | `group_message_recall`                    | 事件场景                                             |
| message_id | string                                    | 被撤回的消息 ID                                      |
| target?    | [用户信息](../struct/contact.md#用户信息) | 被撤回消息的原作者（缺省表示 `user` 撤回自己的消息） |

@tab 示例

```js
{
  id: "notice_10006",
  type: "notice",
  scene: "group_message_recall",
  time: 1755404750,
  user: { id: "20002", name: "Alice", card: "Alice", role: "admin" },
  group: { id: "789000", name: "开发交流群" },
  message_id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  target: { id: "30003", name: "Bob" }
}
```

:::

### `user_poke` 私聊戳一戳通知

::: tabs

@tab 定义

继承自[用户事件基类](README.md#用户事件基类)

| 参数名          | 类型        | 描述                 |
| --------------- | ----------- | -------------------- |
| type            | `notice`    | 事件类型             |
| scene           | `user_poke` | 事件场景             |
| is_self?        | `true`      | 是否由机器人自身发出 |
| is_self_target? | `true`      | 被戳目标是否为自身   |

@tab 示例

```js
{
  id: "notice_10007",
  type: "notice",
  scene: "user_poke",
  time: 1755404760,
  user: { id: "20002", name: "Alice" },
  is_self_target: true
}
```

:::

### `group_poke` 群戳一戳通知

::: tabs

@tab 定义

继承自[群事件基类](README.md#群事件基类)

| 参数名  | 类型                                          | 描述                                 |
| ------- | --------------------------------------------- | ------------------------------------ |
| type    | `notice`                                      | 事件类型                             |
| scene   | `group_poke`                                  | 事件场景                             |
| target? | [群成员信息](../struct/contact.md#群成员信息) | 被戳群成员（缺省表示发起者戳了自己） |

@tab 示例

```js
{
  id: "notice_10008",
  type: "notice",
  scene: "group_poke",
  time: 1755404770,
  user: { id: "20002", name: "Alice", card: "Alice", role: "member" },
  group: { id: "789000", name: "开发交流群" },
  target: { id: "30003", name: "Bob", card: "Bob", role: "member" }
}
```

:::

## 文件、群成员、精华消息与表情回应

### `user_file_upload` / `group_file_upload` 文件上传通知

::: tabs

@tab 定义

分别继承自[用户事件基类](README.md#用户事件基类)与[群事件基类](README.md#群事件基类)：

| 参数名   | 类型                                                                | 描述                                        |
| -------- | ------------------------------------------------------------------- | ------------------------------------------- |
| type     | `notice`                                                            | 事件类型                                    |
| scene    | `user_file_upload` \| `group_file_upload`                           | 事件场景                                    |
| is_self? | `true`                                                              | 仅 `user_file_upload`：是否为自己发送的文件 |
| file     | [媒体文件消息](../struct/message.md#媒体文件消息)（`type: "file"`） | 上传的文件消息段                            |

@tab 示例

```js
// user_file_upload
{
  id: "notice_10009",
  type: "notice",
  scene: "user_file_upload",
  time: 1755404780,
  user: { id: "20002", name: "Alice" },
  file: {
    type: "file",
    data: "id",
    id: "file_10001",
    name: "notes.pdf",
    size: 102400
  }
}

// group_file_upload
{
  id: "notice_10010",
  type: "notice",
  scene: "group_file_upload",
  time: 1755404785,
  user: { id: "20002", name: "Alice", card: "Alice", role: "member" },
  group: { id: "789000", name: "开发交流群" },
  file: {
    type: "file",
    data: "id",
    id: "file_10002",
    name: "spec.pdf",
    size: 204800
  }
}
```

:::

### `group_essence_message_add` / `group_essence_message_del` 群精华消息通知

::: tabs

@tab 定义

继承自[群事件基类](README.md#群事件基类)

| 参数名     | 类型                                                       | 描述               |
| ---------- | ---------------------------------------------------------- | ------------------ |
| type       | `notice`                                                   | 事件类型           |
| scene      | `group_essence_message_add` \| `group_essence_message_del` | 设为精华或移出精华 |
| message_id | string                                                     | 目标消息 ID        |

@tab 示例

```js
{
  id: "notice_10011",
  type: "notice",
  scene: "group_essence_message_add",
  time: 1755404790,
  user: { id: "20002", name: "Alice", card: "Alice", role: "admin" },
  group: { id: "789000", name: "开发交流群" },
  message_id: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

:::

### `group_member_add` / `group_member_del` 群成员增减通知

::: tabs

@tab 定义

继承自[群事件基类](README.md#群事件基类)

| 参数名    | 类型                                          | 描述                           |
| --------- | --------------------------------------------- | ------------------------------ |
| type      | `notice`                                      | 事件类型                       |
| scene     | `group_member_add` \| `group_member_del`      | 成员入群或退群/被踢            |
| operator? | [群成员信息](../struct/contact.md#群成员信息) | 审批同意入群或执行踢人的管理员 |
| invitor?  | [群成员信息](../struct/contact.md#群成员信息) | 邀请该成员入群的群成员         |

@tab 示例

```js
{
  id: "notice_10012",
  type: "notice",
  scene: "group_member_add",
  time: 1755404800,
  user: { id: "30003", name: "Bob", card: "Bob", role: "member" },
  group: { id: "789000", name: "开发交流群" },
  operator: { id: "20002", name: "Alice", card: "Alice", role: "admin" }
}
```

:::

### 消息表情回应通知

::: tabs

@tab 定义

- 私聊场景：`user_message_reaction_add` \| `user_message_reaction_del`（继承自[用户事件基类](README.md#用户事件基类)）
- 群聊场景：`group_message_reaction_add` \| `group_message_reaction_del`（继承自[群事件基类](README.md#群事件基类)）

| 参数名     | 类型                           | 描述                                                                                         |
| ---------- | ------------------------------ | -------------------------------------------------------------------------------------------- |
| type       | `notice`                       | 事件类型                                                                                     |
| scene      | 见上方 4 种表情回应场景        | 事件场景                                                                                     |
| message_id | string                         | 目标消息 ID                                                                                  |
| data       | `{ type: "face", id: string }` | 表情回应数据（TypeScript 与 Rust 均按规范序列化为 `data`，同时反序列化兼容 `reaction` 别名） |

@tab 示例

```js
// user_message_reaction_add
{
  id: "notice_10013",
  type: "notice",
  scene: "user_message_reaction_add",
  time: 1755404810,
  user: { id: "20002", name: "Alice" },
  message_id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  data: { type: "face", id: "14" }
}

// group_message_reaction_add
{
  id: "notice_10014",
  type: "notice",
  scene: "group_message_reaction_add",
  time: 1755404815,
  user: { id: "20002", name: "Alice", card: "Alice", role: "member" },
  group: { id: "789000", name: "开发交流群" },
  message_id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  data: { type: "face", id: "14" }
}
```

:::
