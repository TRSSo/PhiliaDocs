---
title: 消息事件
icon: code
order: 2
category:
  - 开发指南
  - 应用协议
  - 事件
---

## 消息事件基类

::: tabs

@tab 定义

| 参数名  | 类型                                    | 描述         |
| ------- | --------------------------------------- | ------------ |
| type    | `message`                               | 事件类型     |
| message | [消息段](../struct/message.md#消息段)[] | 消息段数组   |
| summary | string                                  | 消息可读摘要 |

@tab 示例

```js
{
  type: "message",
  message: [{ type: "text", data: "你好，世界" }],
  summary: "你好，世界"
}
```

:::

## 用户消息事件

::: tabs

@tab 定义

继承自[用户事件基类](README.md#用户事件基类)和[消息事件基类](#消息事件基类)

| 参数名   | 类型    | 描述                                                                     |
| -------- | ------- | ------------------------------------------------------------------------ |
| scene    | `user`  | 事件场景                                                                 |
| is_self? | boolean | 若为机器人自身在其他终端发出的私聊消息则为 `true`（判真请写 `=== true`） |

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  type: "message",
  scene: "user",
  time: 1755404533,
  user: { id: "tty_user", name: "终端用户" },
  message: [{ type: "text", data: "你好" }],
  summary: "你好"
}
```

:::

## 群消息事件

::: tabs

@tab 定义

继承自[群事件基类](README.md#群事件基类)和[消息事件基类](#消息事件基类)

| 参数名 | 类型    | 描述     |
| ------ | ------- | -------- |
| scene  | `group` | 事件场景 |

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  type: "message",
  scene: "group",
  time: 1755404533,
  user: { id: "tty_user", name: "终端用户", card: "" },
  group: { id: "tty_group", name: "终端" },
  message: [{ type: "text", data: "你好" }],
  summary: "你好"
}
```

:::
