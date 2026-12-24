---
title: 消息与文件 API
icon: code
order: 4
category:
  - 开发指南
  - 应用协议
  - API
---

## `sendMsg` 发送消息

::: tabs

@tab 定义

| 参数名 | 类型                              | 描述                                                                                             |
| ------ | --------------------------------- | ------------------------------------------------------------------------------------------------ |
| scene  | `user` \| `group`                 | 发送场景                                                                                         |
| id     | string                            | 目标用户 ID 或群 ID                                                                              |
| data   | [消息](../struct/message.md#消息) | 要发送的消息内容（推荐传标准 `MessageSegment[]`，TS 与 Rust 实现端亦均兼容字符串及单消息段简写） |

返回参数：[发送消息返回](../struct/message.md#发送消息返回)（`RSendMsg`）

@tab 示例

```js
{
  scene: "group",
  id: "789000",
  data: [
    { type: "mention", data: "user", id: "20002" },
    { type: "text", data: " 你好，世界" }
  ]
}
```

@tab 响应

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  time: 1755404533
}
```

:::

## `sendMultiMsg` 发送合并转发消息

::: tabs

@tab 定义

| 参数名 | 类型                                                          | 描述                 |
| ------ | ------------------------------------------------------------- | -------------------- |
| scene  | `user` \| `group`                                             | 发送场景             |
| id     | string                                                        | 目标用户 ID 或群 ID  |
| data   | [合并转发消息节点](../struct/message.md#合并转发消息节点)`[]` | 合并转发消息节点数组 |

返回参数：[发送消息返回](../struct/message.md#发送消息返回)`[]`

@tab 示例

```js
{
  scene: "group",
  id: "789000",
  data: [
    {
      user: { id: "20002", name: "Alice" },
      message: [{ type: "text", data: "第一条消息" }],
      time: 1755404500
    },
    {
      user: { id: "30003", name: "Bob" },
      message: [{ type: "text", data: "第二条消息" }],
      time: 1755404510
    }
  ]
}
```

@tab 响应

```js
;[
  {
    id: "01K2V46ZV3FDCGY5FDWPGCHT1C",
    time: 1755404535,
  },
]
```

:::

## `sendMsgForward` 转发单条已有消息

::: tabs

@tab 定义

| 参数名 | 类型              | 描述                |
| ------ | ----------------- | ------------------- |
| scene  | `user` \| `group` | 转发目标场景        |
| id     | string            | 转发目标用户或群 ID |
| mid    | string            | 被转发的原消息 ID   |

返回参数：[发送消息返回](../struct/message.md#发送消息返回)

@tab 示例

```js
{
  scene: "group",
  id: "789000",
  mid: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

@tab 响应

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1D",
  time: 1755404540
}
```

:::

## `getMsg` 获取单条消息

::: tabs

@tab 定义

| 参数名 | 类型   | 描述    |
| ------ | ------ | ------- |
| id     | string | 消息 ID |

返回参数：[消息事件](../event/message.md)（`UserMessage \| GroupMessage`）

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

@tab 响应

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  type: "message",
  scene: "group",
  time: 1755404533,
  user: { id: "20002", name: "Alice", card: "Alice", role: "member" },
  group: { id: "789000", name: "开发交流群" },
  message: [{ type: "text", data: "你好，世界" }],
  summary: "你好，世界"
}
```

:::

## `delMsg` 撤回消息

::: tabs

@tab 定义

| 参数名 | 类型   | 描述            |
| ------ | ------ | --------------- |
| id     | string | 要撤回的消息 ID |

返回参数：无

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

:::

## `getFile` 获取文件内容或链接

根据文件消息段中的文件标识符 `id` 获取可下载的 URL 或二进制内容。

::: tabs

@tab 定义

| 参数名 | 类型   | 描述       |
| ------ | ------ | ---------- |
| id     | string | 文件标识符 |

返回参数：[二进制文件消息](../struct/message.md#二进制文件消息) \| [URL文件消息](../struct/message.md#url文件消息)（TypeScript 实现端固定附带 `type: "file"`，Rust `FileSegment` 反序列化同时兼容带或不带外层 `type` 字段，调用方可按 `data` 字段区分 `"url"` 或 `"binary"`）

@tab 示例

```js
{
  id: "file_10001"
}
```

@tab 响应

```js
{
  type: "file",
  name: "report.pdf",
  size: 102400,
  data: "url",
  url: "https://example.com/files/report.pdf"
}
```

:::

## `getChatHistory` 获取历史消息记录

::: tabs

@tab 定义

| 参数名 | 类型                           | 描述                                                                                    |
| ------ | ------------------------------ | --------------------------------------------------------------------------------------- |
| type   | `message` \| `user` \| `group` | `message` 表示从指定消息 ID 处锚定查询；`user` / `group` 表示从对应会话最新消息开始查询 |
| id     | string                         | 锚点消息 ID、用户 ID 或群 ID                                                            |
| count? | number                         | 获取的消息条数                                                                          |
| newer? | boolean                        | 为 `true` 时向更新方向获取，缺省或 `false` 时向更早历史方向获取                         |

返回参数：[消息事件](../event/message.md)`[]`

@tab 示例

```js
{
  type: "group",
  id: "789000",
  count: 20,
  newer: false
}
```

@tab 响应

```js
;[
  {
    id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
    type: "message",
    scene: "group",
    time: 1755404533,
    user: { id: "20002", name: "Alice", card: "Alice", role: "member" },
    group: { id: "789000", name: "开发交流群" },
    message: [{ type: "text", data: "你好，世界" }],
    summary: "你好，世界",
  },
]
```

:::
