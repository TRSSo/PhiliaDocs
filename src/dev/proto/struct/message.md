---
title: 消息结构
icon: code
order: 3
category:
  - 开发指南
  - 应用协议
  - 结构体
---

## 消息基类

::: tabs

@tab 定义

| 参数名 | 类型   | 描述         |
| ------ | ------ | ------------ |
| type   | string | 消息类型     |
| data   | 未知   | 消息数据     |
| raw?   | 未知   | 平台原始字段 |

@tab 示例

```js
{
  type: "text",
  data: "你好，世界",
  raw: {}
}
```

:::

## 文本消息

::: tabs

@tab 定义

继承自[消息基类](#消息基类)

| 参数名    | 类型   | 描述                                        |
| --------- | ------ | ------------------------------------------- |
| type      | `text` | 消息类型                                    |
| data      | string | 文本数据                                    |
| markdown? | string | Markdown 数据，平台支持则转为 Markdown 消息 |
| url?      | string | URL 数据，平台支持则转为链接消息            |

@tab 示例

```js
{
  type: "text",
  data: "你好，世界",
  markdown: "**你好，世界**",
  url: "https://example.com/docs"
}
```

:::

## 提及消息基类

::: tabs

@tab 定义

继承自[消息基类](#消息基类)

| 参数名 | 类型      | 描述         |
| ------ | --------- | ------------ |
| type   | `mention` | 消息类型     |
| data   | string    | 提及目标类型 |

@tab 示例

```js
{
  type: "mention",
  data: "user"
}
```

:::

## 提及用户消息

::: tabs

@tab 定义

继承自[提及消息基类](#提及消息基类)

| 参数名 | 类型   | 描述         |
| ------ | ------ | ------------ |
| data   | `user` | 提及目标类型 |
| id     | string | 用户标识符   |
| name?  | string | 用户名       |

@tab 示例

```js
{
  type: "mention",
  data: "user",
  id: "20002",
  name: "Alice"
}
```

:::

## 提及全体成员消息

::: tabs

@tab 定义

继承自[提及消息基类](#提及消息基类)

| 参数名 | 类型  | 描述         |
| ------ | ----- | ------------ |
| data   | `all` | 提及目标类型 |

@tab 示例

```js
{
  type: "mention",
  data: "all"
}
```

:::

## 回复消息

::: tabs

@tab 定义

继承自[消息基类](#消息基类)

| 参数名   | 类型    | 描述     |
| -------- | ------- | -------- |
| type     | `reply` | 消息类型 |
| data     | string  | 消息 ID  |
| summary? | string  | 消息摘要 |

@tab 示例

```js
{
  type: "reply",
  data: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  summary: "你好，世界"
}
```

:::

## 文件消息基类

::: tabs

@tab 定义

继承自[消息基类](#消息基类)

| 参数名   | 类型                                | 描述                                                          |
| -------- | ----------------------------------- | ------------------------------------------------------------- |
| name     | string                              | 文件名                                                        |
| summary? | string                              | 文件摘要                                                      |
| size?    | number                              | 文件字节数                                                    |
| data     | `id` \| `binary` \| `url` \| `path` | 文件数据类型                                                  |
| id?      | string                              | 文件标识符                                                    |
| binary?  | Buffer \| string                    | 文件二进制或 `base64://`（跨 TS/RS 通信请统一用 `base64://`） |
| url?     | string                              | 文件链接 `https?://`                                          |
| path?    | string                              | 本地文件路径                                                  |

@tab 示例

```js
{
  type: "file",
  name: "report.pdf",
  summary: "月度报告",
  size: 102400,
  data: "url",
  url: "https://example.com/files/report.pdf"
}
```

:::

## ID文件消息

::: tabs

@tab 定义

继承自[文件消息基类](#文件消息基类)

| 参数名 | 类型   | 描述                                              |
| ------ | ------ | ------------------------------------------------- |
| data   | `id`   | 文件数据类型                                      |
| id     | string | 文件标识符（使用 API `getFile({ id })` 获取文件） |

@tab 示例

```js
{
  type: "file",
  name: "report.pdf",
  size: 102400,
  data: "id",
  id: "file_10001"
}
```

:::

## 二进制文件消息

::: tabs

@tab 定义

继承自[文件消息基类](#文件消息基类)

| 参数名 | 类型                           | 描述                                                                                                  |
| ------ | ------------------------------ | ----------------------------------------------------------------------------------------------------- |
| data   | `binary`                       | 文件数据类型                                                                                          |
| binary | Buffer \| Uint8Array \| string | 文件二进制或 `base64://`（跨语言规范为 `base64://`，双端亦自动桥接 `MsgPack` 二进制与 JSON `Buffer`） |

@tab 示例

```js
{
  type: "image",
  name: "sample.png",
  summary: "示例图片",
  data: "binary",
  binary: "base64://iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
}
```

:::

## URL文件消息

::: tabs

@tab 定义

继承自[文件消息基类](#文件消息基类)

| 参数名 | 类型   | 描述         |
| ------ | ------ | ------------ |
| data   | `url`  | 文件数据类型 |
| url    | string | 文件链接     |

@tab 示例

```js
{
  type: "image",
  name: "banner.png",
  summary: "封面图片",
  data: "url",
  url: "https://example.com/images/banner.png"
}
```

:::

## 本地文件消息

::: tabs

@tab 定义

继承自[文件消息基类](#文件消息基类)

| 参数名 | 类型   | 描述                                 |
| ------ | ------ | ------------------------------------ |
| data   | `path` | 文件数据类型                         |
| path   | string | 文件路径（请先判断是否位于同一系统） |

@tab 示例

```js
{
  type: "file",
  name: "notes.txt",
  data: "path",
  path: "/data/files/notes.txt"
}
```

:::

## 媒体文件消息

::: tabs

@tab 定义

继承自[ID文件消息](#id文件消息) \| [二进制文件消息](#二进制文件消息) \| [URL文件消息](#url文件消息) \| [本地文件消息](#本地文件消息)

| 参数名 | 类型                                               | 描述     |
| ------ | -------------------------------------------------- | -------- |
| type   | `file` \| `image` \| `voice` \| `audio` \| `video` | 消息类型 |

@tab 示例

```js
{
  type: "image",
  name: "photo.png",
  summary: "示例图片",
  data: "url",
  url: "https://example.com/images/photo.png"
}
```

:::

::: info
`voice` 是语音类型，通常音质较低；`audio` 是音频类型，注重音质。
为保证音质，不支持音频消息的平台，应改为发送文件而不是语音。
:::

## 按钮基类

::: tabs

@tab 定义

| 参数名        | 类型               | 描述                             |
| ------------- | ------------------ | -------------------------------- |
| text          | string             | 按钮上的文字                     |
| clicked_text? | string             | 按钮点击后的文字                 |
| permission?   | string \| string[] | 允许点击按钮的用户 ID 或 ID 数组 |
| `[平台名]`    | 未知               | 平台额外字段，非目标平台忽略     |

@tab 示例

```js
{
  text: "查看详情",
  clicked_text: "已查看",
  permission: ["10001", "20002"]
}
```

:::

## 链接按钮

::: tabs

@tab 定义

继承自[按钮基类](#按钮基类)

| 参数名 | 类型   | 描述     |
| ------ | ------ | -------- |
| link   | string | 按钮链接 |

@tab 示例

```js
{
  text: "打开文档",
  link: "https://example.com/docs"
}
```

:::

## 输入按钮

::: tabs

@tab 定义

继承自[按钮基类](#按钮基类)

| 参数名 | 类型    | 描述         |
| ------ | ------- | ------------ |
| input  | string  | 输入数据     |
| send?  | boolean | 是否直接发送 |

@tab 示例

```js
{
  text: "发送帮助命令",
  input: "/help",
  send: true
}
```

:::

## 回调按钮

::: tabs

@tab 定义

继承自[按钮基类](#按钮基类)

| 参数名   | 类型   | 描述     |
| -------- | ------ | -------- |
| callback | string | 回调数据 |

@tab 示例

```js
{
  text: "确认操作",
  clicked_text: "已确认",
  callback: "action:confirm:10001",
  permission: "20002"
}
```

:::

## 按钮消息

::: tabs

@tab 定义

继承自[消息基类](#消息基类)

| 参数名 | 类型                                                                          | 描述            |
| ------ | ----------------------------------------------------------------------------- | --------------- |
| type   | `button`                                                                      | 消息类型        |
| data   | ([链接按钮](#链接按钮) \| [输入按钮](#输入按钮) \| [回调按钮](#回调按钮))[][] | 按钮 `[行][列]` |

@tab 示例

```js
{
  type: "button",
  data: [
    [
      { text: "打开文档", link: "https://example.com/docs" },
      { text: "帮助", input: "/help", send: true }
    ],
    [
      { text: "确认", callback: "action:confirm:10001" }
    ]
  ]
}
```

:::

## 扩展消息

::: tabs

@tab 定义

继承自[消息基类](#消息基类)

| 参数名 | 类型     | 描述                               |
| ------ | -------- | ---------------------------------- |
| type   | `extend` | 消息类型                           |
| extend | string   | 扩展消息类型，目标平台不支持则忽略 |
| data   | 未知     | 扩展消息数据                       |

@tab 示例

```js
{
  type: "extend",
  extend: "location",
  data: {
    lat: 39.9042,
    lng: 116.4074,
    title: "示例位置"
  }
}
```

:::

## 平台消息

::: tabs

@tab 定义

继承自[消息基类](#消息基类)

使用模式匹配平台名，不匹配则忽略：

- `include`：目标在匹配列表中
- `exclude`：目标不在匹配列表中
- `regexp`：目标符合匹配列表中的正则表达式

| 参数名 | 类型                               | 描述                       |
| ------ | ---------------------------------- | -------------------------- |
| type   | `platform`                         | 消息类型                   |
| mode   | `include` \| `exclude` \| `regexp` | 匹配模式                   |
| list   | string \| string[]                 | 平台名匹配列表或正则表达式 |
| data   | 未知                               | 平台消息数据               |

@tab 示例

```js
{
  type: "platform",
  mode: "include",
  list: ["oicq", "milky"],
  data: {
    type: "face",
    id: 14
  }
}
```

:::

## 消息段

::: tabs

@tab 定义

包含以上所有具体消息类型的联合类型（`MessageSegment`）。

@tab 示例

```js
{
  type: "text",
  data: "你好，世界"
}
```

:::

## 消息

:::: tabs

@tab 定义

在调用发送类 API（`sendMsg`、`sendMultiMsg`）时，TypeScript 与 Rust（`philia-rs`）实现端均兼容纯文本 `string`、单条消息段对象或消息段数组简写：

`string` \| [消息段](#消息段) \| (`string` \| [消息段](#消息段))[]

所有实现端向应用端推送事件（以及返回历史消息）时，固定使用标准消息段数组：[消息段](#消息段)`[]`

::: tip 线协议推荐写法

编写通用 SDK 或跨语言调用方时，推荐优先发送规范化的 [消息段](#消息段)`[]` 数组（例如 `[{ type: "text", data: "你好，世界" }]`）。

:::

@tab 示例

```js
// 标准消息段数组（事件推送固定格式，且 TypeScript / Rust 双端通用）
;[
  { type: "mention", data: "user", id: "20002", name: "Alice" },
  { type: "text", data: " 你好，世界" },
]

// 纯文本字符串或单消息段简写（发送消息时 TypeScript 与 Rust 实现端均支持）
;("你好，世界")
;({ type: "text", data: "你好，世界" })
```

::::

## 发送消息返回

::: tabs

@tab 定义

调用 `sendMsg`、`sendMultiMsg`、`sendMsgForward` 等接口返回的结果结构（`RSendMsg`）：

| 参数名   | 类型     | 描述                          |
| -------- | -------- | ----------------------------- |
| id       | string   | 发送后的消息 ID               |
| time     | number   | 消息发送时间，Unix 时间戳(秒) |
| file_id? | string[] | 本次消息关联的文件 ID 列表    |
| raw?     | 未知     | 平台原始返回字段              |

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  time: 1755404533,
  file_id: ["file_10001"]
}
```

:::

## 合并转发消息节点

::: tabs

@tab 定义

用于 `sendMultiMsg` 发送或 `getForwardMsg` 接收的合并转发节点结构（`Forward`）：

| 参数名   | 类型                                                   | 描述                                                                          |
| -------- | ------------------------------------------------------ | ----------------------------------------------------------------------------- |
| message  | [消息](#消息)                                          | 节点内的消息内容（接收时固定为 `[消息段](#消息段)[]`，发送时双端亦兼容简写）  |
| summary? | string                                                 | 消息摘要（仅接收时提供）                                                      |
| time?    | number                                                 | 节点显示时间，Unix 时间戳(秒)                                                 |
| user?    | `Partial<User>`（见[用户信息](./contact.md#用户信息)） | 节点显示的发送用户信息（对接 Rust `ForwardNode` 时若提供则必填 `id`、`name`） |
| group?   | `Partial<Group>`（见[群信息](./contact.md#群信息)）    | 节点关联的来源群信息（对接 Rust `ForwardNode` 时若提供则必填 `id`、`name`）   |

@tab 示例

```js
{
  message: [{ type: "text", data: "你好，世界" }],
  summary: "你好，世界",
  time: 1755404533,
  user: {
    id: "20002",
    name: "Alice"
  },
  group: {
    id: "789000",
    name: "开发交流群"
  }
}
```

:::

## 合并转发消息段

::: tabs

@tab 定义

继承自[消息基类](#消息基类)，用于在消息段数组中引用或内联传递合并转发记录：

| 参数名 | 类型                                    | 描述                                       |
| ------ | --------------------------------------- | ------------------------------------------ |
| type   | `forward`                               | 消息类型                                   |
| data   | `id` \| `nodes`                         | 数据形式：仅携带转发 ID，或内联节点数组    |
| id?    | string                                  | 合并转发标识符（`data: "id"` 时必填）      |
| nodes? | [合并转发消息节点](#合并转发消息节点)[] | 内联转发节点列表（`data: "nodes"` 时必填） |

@tab 示例

```js
// 引用式转发
{
  type: "forward",
  data: "id",
  id: "fwd_01K2V46ZV3FDCGY5FDWPGCHT1B"
}

// 内联式转发
{
  type: "forward",
  data: "nodes",
  nodes: [
    {
      message: [{ type: "text", data: "你好，世界" }],
      user: { id: "20002", name: "Alice" }
    }
  ]
}
```

:::
