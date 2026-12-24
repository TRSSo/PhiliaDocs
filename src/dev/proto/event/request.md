---
title: 请求事件
icon: code
order: 4
category:
  - 开发指南
  - 应用协议
  - 事件
---

请求事件（`type: "request"`）可通过[请求 API](../api/request.md)（`setRequest`）或插件上下文 `ctx.request(result, reason?, block?)` 进行审批处理。

## 请求事件基类

::: tabs

@tab 定义

继承自[用户事件基类](README.md#用户事件基类)

| 参数名  | 类型                                               | 描述         |
| ------- | -------------------------------------------------- | ------------ |
| type    | `request`                                          | 事件类型     |
| state   | `pending` \| `accepted` \| `rejected` \| `ignored` | 当前请求状态 |
| reason? | string                                             | 申请验证附言 |

@tab 示例

```js
{
  id: "req_10001",
  type: "request",
  scene: "user_add",
  time: 1755404600,
  user: { id: "20002", name: "Alice" },
  state: "pending",
  reason: "你好，请求添加好友"
}
```

:::

## `user_add` 加好友请求

::: tabs

@tab 定义

继承自[请求事件基类](#请求事件基类)

| 参数名 | 类型       | 描述     |
| ------ | ---------- | -------- |
| scene  | `user_add` | 事件场景 |

@tab 示例

```js
{
  id: "req_10001",
  type: "request",
  scene: "user_add",
  time: 1755404600,
  user: { id: "123456", name: "Alice" },
  state: "pending",
  reason: "你好，请求添加好友"
}
```

:::

## `group_add` / `group_invite` 入群申请与邀请加群

::: tabs

@tab 定义

继承自[请求事件基类](#请求事件基类)

| 参数名  | 类型                                      | 描述                                                     |
| ------- | ----------------------------------------- | -------------------------------------------------------- |
| scene   | `group_add` \| `group_invite`             | `group_add` 为用户申请入群，`group_invite` 为邀请入群    |
| group   | [群信息](../struct/contact.md#群信息)     | 目标群信息                                               |
| target? | [用户信息](../struct/contact.md#用户信息) | 被邀请的用户（缺省表示 `user` 主动申请或邀请机器人入群） |

@tab 示例

```js
// group_add（用户申请入群）
{
  id: "789000:42",
  type: "request",
  scene: "group_add",
  time: 1755404650,
  user: { id: "123456", name: "Alice" },
  group: { id: "789000", name: "技术交流群" },
  state: "pending",
  reason: "申请入群学习"
}

// group_invite（邀请加入群聊）
{
  id: "789000:43",
  type: "request",
  scene: "group_invite",
  time: 1755404660,
  user: { id: "20002", name: "Bob" },
  group: { id: "789000", name: "技术交流群" },
  state: "pending"
}
```

:::
