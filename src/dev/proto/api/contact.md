---
title: 用户与群 API
icon: code
order: 3
category:
  - 开发指南
  - 应用协议
  - API
---

## 自身信息

### `getSelfInfo` 获取机器人自身信息

::: tabs

@tab 定义

| 参数名   | 类型    | 描述                           |
| -------- | ------- | ------------------------------ |
| refresh? | boolean | 是否跳过本地缓存强制向上游刷新 |

请求参数可为空（`undefined`）。

返回参数：[机器人自身信息](../struct/contact.md#机器人自身信息)

@tab 示例

```js
{
  refresh: false
}
```

@tab 响应

```js
{
  id: "10001",
  name: "PhiliaBot",
  avatar: "https://example.com/avatar/10001.png"
}
```

:::

### `setSelfInfo` 设置机器人自身信息

::: tabs

@tab 定义

| 参数名 | 类型                                                                       | 描述                                           |
| ------ | -------------------------------------------------------------------------- | ---------------------------------------------- |
| data   | `Partial<Self>`（见[机器人自身信息](../struct/contact.md#机器人自身信息)） | 要更新的自身字段（`avatar` 支持传入 `Buffer`） |

返回参数：无

@tab 示例

```js
{
  data: {
    name: "PhiliaBot"
  }
}
```

:::

## 单项信息查询与修改

### `getUserInfo` 获取用户信息

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| id       | string  | 用户 ID          |
| refresh? | boolean | 是否强制刷新缓存 |

返回参数：[用户信息](../struct/contact.md#用户信息)

@tab 示例

```js
{
  id: "20002",
  refresh: false
}
```

@tab 响应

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

### `getGroupInfo` 获取群信息

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| id       | string  | 群 ID            |
| refresh? | boolean | 是否强制刷新缓存 |

返回参数：[群信息](../struct/contact.md#群信息)

@tab 示例

```js
{
  id: "789000",
  refresh: false
}
```

@tab 响应

```js
{
  id: "789000",
  name: "开发交流群",
  avatar: "https://example.com/group/789000.png",
  remark: "",
  whole_mute: false
}
```

:::

### `getGroupMemberInfo` 获取群成员信息

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| id       | string  | 群 ID            |
| uid      | string  | 群成员用户 ID    |
| refresh? | boolean | 是否强制刷新缓存 |

返回参数：[群成员信息](../struct/contact.md#群成员信息)

@tab 示例

```js
{
  id: "789000",
  uid: "20002",
  refresh: false
}
```

@tab 响应

```js
{
  id: "20002",
  name: "Alice",
  card: "Alice（后端）",
  role: "admin",
  title: "维护者",
  mute_time: 0
}
```

:::

### `setInfo` 设置用户或群信息

::: tabs

@tab 定义

| 参数名 | 类型                     | 描述                                                          |
| ------ | ------------------------ | ------------------------------------------------------------- |
| scene  | `user` \| `group`        | 目标场景                                                      |
| id     | string                   | 用户 ID 或群 ID                                               |
| data   | `Partial<User \| Group>` | 要修改的字段（如群 `name`、`whole_mute`，或好友 `remark` 等） |

返回参数：无

@tab 示例

```js
{
  scene: "group",
  id: "789000",
  data: {
    name: "开发交流群",
    whole_mute: false
  }
}
```

:::

### `setGroupMemberInfo` 设置群成员信息

::: tabs

@tab 定义

| 参数名 | 类型                   | 描述                                                                              |
| ------ | ---------------------- | --------------------------------------------------------------------------------- |
| id     | string                 | 群 ID                                                                             |
| uid    | string                 | 群成员用户 ID                                                                     |
| data   | `Partial<GroupMember>` | 要修改的字段（如 `card` 名片、`role` 管理员、`title` 头衔、`mute_time` 禁言秒数） |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  uid: "30003",
  data: {
    card: "Bob（研发）",
    mute_time: 600
  }
}
```

:::

## 关系解除与移出

### `delUser` 删除好友

::: tabs

@tab 定义

| 参数名 | 类型    | 描述                 |
| ------ | ------- | -------------------- |
| id     | string  | 好友用户 ID          |
| block? | boolean | 是否拉黑禁止再次申请 |

返回参数：无

@tab 示例

```js
{
  id: "20002",
  block: false
}
```

:::

### `delGroup` 退群或解散群

::: tabs

@tab 定义

| 参数名   | 类型    | 描述                           |
| -------- | ------- | ------------------------------ |
| id       | string  | 群 ID                          |
| block?   | boolean | 是否不再接收加群消息           |
| dismiss? | boolean | 当自身为群主时，是否直接解散群 |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  block: false,
  dismiss: false
}
```

:::

### `delGroupMember` 移出群成员（踢人）

::: tabs

@tab 定义

| 参数名 | 类型    | 描述                       |
| ------ | ------- | -------------------------- |
| id     | string  | 群 ID                      |
| uid    | string  | 被移出的群成员用户 ID      |
| block? | boolean | 是否拒绝该用户再次申请入群 |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  uid: "30003",
  block: false
}
```

:::

## 批量列表查询

| 方法名                | 请求参数                            | 返回参数                                          | 描述                                     |
| --------------------- | ----------------------------------- | ------------------------------------------------- | ---------------------------------------- |
| `getUserList`         | `{ refresh?: boolean }` 或无        | `string[]`                                        | 获取所有好友/用户 ID 列表                |
| `getUserArray`        | `{ refresh?: boolean }` 或无        | [用户信息](../struct/contact.md#用户信息)`[]`     | 获取所有好友/用户完整信息数组            |
| `getGroupList`        | `{ refresh?: boolean }` 或无        | `string[]`                                        | 获取所有已加入的群 ID 列表               |
| `getGroupArray`       | `{ refresh?: boolean }` 或无        | [群信息](../struct/contact.md#群信息)`[]`         | 获取所有群完整信息数组                   |
| `getGroupMemberList`  | `{ id: string, refresh?: boolean }` | `string[]`                                        | 获取指定群 `id` 的所有成员用户 ID 列表   |
| `getGroupMemberArray` | `{ id: string, refresh?: boolean }` | [群成员信息](../struct/contact.md#群成员信息)`[]` | 获取指定群 `id` 的所有群成员完整信息数组 |

### `getUserList` 获取用户 ID 列表

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| refresh? | boolean | 是否强制刷新缓存 |

请求参数可为空（`undefined`）。

返回参数：`string[]`

@tab 示例

```js
{
  refresh: false
}
```

@tab 响应

```js
;["20002", "30003"]
```

:::

### `getUserArray` 获取用户信息列表

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| refresh? | boolean | 是否强制刷新缓存 |

请求参数可为空（`undefined`）。

返回参数：[用户信息](../struct/contact.md#用户信息)`[]`

@tab 示例

```js
{
  refresh: false
}
```

@tab 响应

```js
;[
  { id: "20002", name: "Alice", remark: "项目成员", block: false },
  { id: "30003", name: "Bob", remark: "", block: false },
]
```

:::

### `getGroupList` 获取群 ID 列表

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| refresh? | boolean | 是否强制刷新缓存 |

请求参数可为空（`undefined`）。

返回参数：`string[]`

@tab 示例

```js
{
  refresh: false
}
```

@tab 响应

```js
;["789000", "789001"]
```

:::

### `getGroupArray` 获取群信息列表

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| refresh? | boolean | 是否强制刷新缓存 |

请求参数可为空（`undefined`）。

返回参数：[群信息](../struct/contact.md#群信息)`[]`

@tab 示例

```js
{
  refresh: false
}
```

@tab 响应

```js
;[
  { id: "789000", name: "开发交流群", whole_mute: false },
  { id: "789001", name: "测试群", whole_mute: false },
]
```

:::

### `getGroupMemberList` 获取群成员 ID 列表

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| id       | string  | 群 ID            |
| refresh? | boolean | 是否强制刷新缓存 |

返回参数：`string[]`

@tab 示例

```js
{
  id: "789000",
  refresh: false
}
```

@tab 响应

```js
;["10001", "20002", "30003"]
```

:::

### `getGroupMemberArray` 获取群成员信息列表

::: tabs

@tab 定义

| 参数名   | 类型    | 描述             |
| -------- | ------- | ---------------- |
| id       | string  | 群 ID            |
| refresh? | boolean | 是否强制刷新缓存 |

返回参数：[群成员信息](../struct/contact.md#群成员信息)`[]`

@tab 示例

```js
{
  id: "789000",
  refresh: false
}
```

@tab 响应

```js
;[
  { id: "20002", name: "Alice", card: "Alice（后端）", role: "admin" },
  { id: "30003", name: "Bob", card: "Bob", role: "member" },
]
```

:::
