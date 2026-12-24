---
title: 系统 API
icon: code
order: 2
category:
  - 开发指南
  - 应用协议
  - API
---

## `getVersion` 获取版本信息

::: tabs

@tab 定义

请求参数：无

返回参数：

| 参数名 | 类型   | 描述       |
| ------ | ------ | ---------- |
| impl   | 结构体 | 实现端信息 |
| proto  | 结构体 | 协议端信息 |

结构体：

| 参数名  | 类型   | 描述   |
| ------- | ------ | ------ |
| id      | string | 标识符 |
| name    | string | 名称   |
| version | string | 版本   |

@tab 响应

```js
{
  impl: { id: "TTY", name: "终端", version: "1" },
  proto: {
    id: "linux",
    name: "Linux x86_64 6.16.1-2-cachyos",
    version: "node v24.5.0 x64"
  }
}
```

:::

## `receiveEvent` 接收事件

向实现端注册一条或多条事件订阅规则，并返回当前连接注册的所有事件列表。匹配到的事件将由实现端通过双向 RPC 调用订阅项中指定的 `handle` 方法推送给当前连接的应用端；传入空数组 `[]` 时不新增订阅，代表查询当前注册的所有事件。

::: tabs

@tab 定义

请求参数：

| 参数名 | 类型                                                                                                         | 描述                                                                   |
| ------ | ------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------- |
| event  | [事件订阅匹配](../event/README.md#事件订阅匹配结构) \| [事件订阅匹配](../event/README.md#事件订阅匹配结构)[] | 单条或数组形式的订阅规则（传入空数组 `[]` 代表查询当前注册的所有事件） |

返回参数：[事件订阅匹配](../event/README.md#事件订阅匹配结构)`[]`

@tab 示例

```js
{
  event: [
    { type: "message", handle: "handle" },
    { type: "notice", handle: "handle" },
    { type: "request", handle: "handle" },
  ]
}
```

@tab 响应

```js
;[
  { type: "message", handle: "handle" },
  { type: "notice", handle: "handle" },
  { type: "request", handle: "handle" },
]
```

:::

## `unreceiveEvent` 取消接收事件

取消当前连接先前注册的事件订阅规则，并返回当前连接注册的所有事件列表；传入空数组 `[]` 时不移除订阅，代表查询当前注册的所有事件。

::: tabs

@tab 定义

请求参数：

| 参数名 | 类型                                                                                                         | 描述                                                           |
| ------ | ------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------- |
| event  | [事件订阅匹配](../event/README.md#事件订阅匹配结构) \| [事件订阅匹配](../event/README.md#事件订阅匹配结构)[] | 要移除的订阅规则（传入空数组 `[]` 代表查询当前注册的所有事件） |

返回参数：[事件订阅匹配](../event/README.md#事件订阅匹配结构)`[]`

@tab 示例

```js
{
  event: { type: "message", handle: "handle" }
}
```

@tab 响应

```js
;[
  { type: "notice", handle: "handle" },
  { type: "request", handle: "handle" },
]
```

:::

## `uploadCacheFile` 上传缓存文件

上传文件至实现端临时缓存目录，返回可在后续文件消息中引用的文件缓存 ID。

::: tabs

@tab 定义

请求参数：

| 参数名 | 类型             | 描述                   |
| ------ | ---------------- | ---------------------- |
| file   | string \| Buffer | 本地文件路径或二进制流 |

返回参数：`string`（缓存文件 ID）

@tab 示例

```js
{
  file: "/tmp/example.png"
}
```

@tab 响应

```js
"cache_file_0195a3f0"
```

:::

## `clearCache` 清空缓存目录

清空实现端临时文件与可释放缓存。

请求参数：无

返回参数：无
