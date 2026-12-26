---
dir: { order: 3 }
title: 事件
icon: code
order: 1
category:
  - 开发指南
  - 应用协议
  - 事件
---

事件用于实现端向应用端实时推送平台消息、通知与请求。应用端通过调用系统 API [`receiveEvent`](../api/system.md#receiveevent-接收事件) 订阅匹配的事件。

## 事件基类

::: tabs

@tab 定义

| 参数名 | 类型                                  | 描述                                                                                 |
| ------ | ------------------------------------- | ------------------------------------------------------------------------------------ |
| id     | string                                | 事件唯一标识符                                                                       |
| type   | `message` \| `notice` \| `request`    | 事件类型                                                                             |
| scene  | string                                | 事件具体场景                                                                         |
| time   | number                                | 事件时间，Unix 时间戳（单位：秒；两端均自动将浮点秒或数字字符串规范化为数值/整数秒） |
| seq?   | number                                | 可选单调递增事件序号，用于断线重连后去重与顺序恢复                                   |
| group? | [群信息](../struct/contact.md#群信息) | 关联的群信息（可选）                                                                 |
| raw?   | 未知                                  | 平台原始事件对象                                                                     |

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  type: "message",
  scene: "user",
  time: 1755404533
}
```

:::

## 用户事件基类

::: tabs

@tab 定义

继承自[事件基类](#事件基类)

| 参数名 | 类型                                      | 描述         |
| ------ | ----------------------------------------- | ------------ |
| user   | [用户信息](../struct/contact.md#用户信息) | 发起事件用户 |

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  type: "notice",
  scene: "user_info",
  time: 1755404533,
  user: { id: "20002", name: "Alice" }
}
```

:::

## 群事件基类

::: tabs

@tab 定义

继承自[事件基类](#事件基类)

| 参数名  | 类型                                          | 描述                                                                                      |
| ------- | --------------------------------------------- | ----------------------------------------------------------------------------------------- |
| user    | [群成员信息](../struct/contact.md#群成员信息) | 发起事件群成员（TypeScript `normalizeEvent` 会自动合并 `member` 字段并补齐字符串 `card`） |
| member? | [群成员信息](../struct/contact.md#群成员信息) | Rust 实现端额外同步附带的强类型群成员信息字段（与 `user` 扩展属性保持双向一致）           |
| group   | [群信息](../struct/contact.md#群信息)         | 发起事件群                                                                                |

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  type: "notice",
  scene: "group_info",
  time: 1755404533,
  user: { id: "20002", name: "Alice", card: "Alice", role: "admin" },
  group: { id: "789000", name: "开发交流群" }
}
```

:::

## 模式匹配结构

::: tabs

@tab 定义

用于按包含、排除或正则表达式过滤 ID 或平台名称（`IModeMatch`）：

| 参数名 | 类型                               | 描述                   |
| ------ | ---------------------------------- | ---------------------- |
| mode   | `include` \| `exclude` \| `regexp` | 匹配模式               |
| list   | string \| string[]                 | 匹配目标或正则字符串组 |

@tab 示例

```js
{
  mode: "include",
  list: ["20002", "30003"]
}
```

:::

## 事件订阅匹配结构

::: tabs

@tab 定义

调用 `receiveEvent` / `unreceiveEvent` 时传入的订阅规则（`Event.Handle`）：

| 参数名 | 类型                               | 描述                                             |
| ------ | ---------------------------------- | ------------------------------------------------ |
| type   | `message` \| `notice` \| `request` | 订阅的事件大类                                   |
| handle | string                             | 实现端推送事件时在应用端回调的 RPC 方法名        |
| scene? | string                             | 限定订阅的具体事件场景（留空则接收该类全部场景） |
| uid?   | [模式匹配结构](#模式匹配结构)      | 按发起事件的用户 ID 过滤                         |
| gid?   | [模式匹配结构](#模式匹配结构)      | 按发起事件的群 ID 过滤                           |

@tab 示例

```js
{
  type: "message",
  handle: "handle",
  scene: "group",
  uid: { mode: "exclude", list: ["30003"] },
  gid: { mode: "include", list: ["789000"] }
}
```

:::

<Catalog />
