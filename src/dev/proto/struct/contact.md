---
title: 用户和群结构
icon: code
order: 2
category:
  - 开发指南
  - 应用协议
  - 结构体
---

## 机器人自身信息

::: tabs

@tab 定义

| 参数名          | 类型             | 描述                                                               |
| --------------- | ---------------- | ------------------------------------------------------------------ |
| id              | string           | 用户标识符                                                         |
| name            | string           | 用户名                                                             |
| avatar?         | string \| Buffer | 头像链接或数据（仅调用 `setSelfInfo` 设置头像时允许传入 `Buffer`） |
| `[key: string]` | 未知             | 平台扩展字段                                                       |

@tab 示例

```js
{
  id: "10001",
  name: "PhiliaBot",
  avatar: "https://example.com/avatar/10001.png"
}
```

:::

## 用户信息

::: tabs

@tab 定义

继承自[机器人自身信息](#机器人自身信息)

| 参数名  | 类型    | 描述     |
| ------- | ------- | -------- |
| remark? | string  | 备注     |
| block?  | boolean | 是否拉黑 |

@tab 示例

```js
{
  id: "20002",
  name: "Alice",
  avatar: "https://example.com/avatar/20002.png",
  remark: "项目成员",
  block: false
}
```

:::

## 群信息

::: tabs

@tab 定义

| 参数名          | 类型    | 描述             |
| --------------- | ------- | ---------------- |
| id              | string  | 群标识符         |
| name            | string  | 群名             |
| avatar?         | string  | 群头像           |
| remark?         | string  | 群备注           |
| whole_mute?     | boolean | 是否开启全员禁言 |
| `[key: string]` | 未知    | 平台扩展字段     |

@tab 示例

```js
{
  id: "789000",
  name: "开发交流群",
  avatar: "https://example.com/group/789000.png",
  remark: "技术讨论",
  whole_mute: false
}
```

:::

## 群成员信息

::: tabs

@tab 定义

继承自[用户信息](#用户信息)

| 参数名     | 类型                           | 描述                                                                                                   |
| ---------- | ------------------------------ | ------------------------------------------------------------------------------------------------------ |
| card       | string                         | 群名片                                                                                                 |
| role?      | `owner` \| `admin` \| `member` | 群成员权限角色                                                                                         |
| title?     | string                         | 群专属头衔                                                                                             |
| mute_time? | number                         | 读取时为禁言到期 Unix 时间戳（秒）；调用 `setGroupMemberInfo` 设置时为禁言持续秒数（`0` 表示解除禁言） |

@tab 示例

```js
{
  id: "20002",
  name: "Alice",
  avatar: "https://example.com/avatar/20002.png",
  remark: "项目成员",
  block: false,
  card: "Alice（后端）",
  role: "admin",
  title: "维护者",
  mute_time: 0
}
```

:::
