---
title: 请求 API
icon: code
order: 5
category:
  - 开发指南
  - 应用协议
  - API
---

## `getRequestArray` 获取请求列表

获取当前待处理或近期收到的好友及群请求事件列表。

::: tabs

@tab 定义

| 参数名 | 类型                                        | 描述                           |
| ------ | ------------------------------------------- | ------------------------------ |
| scene? | `user_add` \| `group_add` \| `group_invite` | 按请求场景过滤（缺省返回全部） |
| count? | number                                      | 最大返回数量                   |

请求参数可为空（`undefined`）。

返回参数：[请求事件](../event/request.md)`[]`

@tab 示例

```js
{
  scene: "group_add",
  count: 20
}
```

@tab 响应

```js
;[
  {
    id: "789000:42",
    type: "request",
    scene: "group_add",
    time: 1755404650,
    user: { id: "20002", name: "Alice" },
    group: { id: "789000", name: "开发交流群" },
    state: "pending",
    reason: "申请加入开发交流群",
  },
]
```

:::

## `setRequest` 处理请求

同意或拒绝加好友申请、加群申请或入群邀请。

::: tabs

@tab 定义

| 参数名  | 类型    | 描述                                     |
| ------- | ------- | ---------------------------------------- |
| id      | string  | 请求事件的 `id`                          |
| result  | boolean | `true` 表示同意，`false` 表示拒绝        |
| reason? | string  | 拒绝原因或同意后的好友备注（视平台支持） |
| block?  | boolean | 是否拉黑并禁止对方再次发起申请           |

返回参数：无

@tab 示例

```js
{
  id: "789000:42",
  result: true,
  reason: "",
  block: false
}
```

:::
