---
title: 扩展与平台可选 API
icon: code
order: 6
category:
  - 开发指南
  - 应用协议
  - API
---

除所有实现端通用的标准基础 API（`Base`）外，Philia 在 `API.Extend`（`Partial<IAPI<Extend>>`）中定义了一系列平台可选扩展 API。应用端在调用前可通过 [`getHandleList`](../../call.md#📝-获取可用方法) 或判空检查确认目标实现端是否支持对应方法。

## 互动、转发与点赞

| 方法名                | 请求参数                                                                                          | 返回参数                                                      | 描述                                        |
| --------------------- | ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------- | ------------------------------------------- |
| `getForwardMsg`       | `{ id: string }`                                                                                  | [合并转发消息节点](../struct/message.md#合并转发消息节点)`[]` | 根据转发 `id` 解析合并转发消息详情          |
| `sendPoke`            | `{ scene: "user" \| "group", id: string, tid: string }`                                           | 无                                                            | 发送私聊或群聊戳一戳（`tid` 为被戳用户 ID） |
| `setReaction`         | `{ type: "message" \| "user" \| "group", id: string, eid: string, etype?: number, seq?: number }` | 无                                                            | 为指定消息添加表情回应                      |
| `delReaction`         | `{ type: "message" \| "user" \| "group", id: string, eid: string, etype?: number, seq?: number }` | 无                                                            | 取消指定消息上的表情回应                    |
| `sendUserLike`        | `{ id: string, times: number }`                                                                   | 无                                                            | 给指定用户资料卡点赞                        |
| `addUserBack`         | `{ id: string, seq: number, remark: string }`                                                     | 无                                                            | 回添单向好友                                |
| `searchUserSameGroup` | `{ id: string }`                                                                                  | [群信息](../struct/contact.md#群信息)`[]`                     | 查询与指定用户的共同群列表                  |

### `getForwardMsg` 获取合并转发消息详情

::: tabs

@tab 定义

| 参数名 | 类型   | 描述            |
| ------ | ------ | --------------- |
| id     | string | 合并转发消息 ID |

返回参数：[合并转发消息节点](../struct/message.md#合并转发消息节点)`[]`

@tab 示例

```js
{
  id: "forward_10001"
}
```

@tab 响应

```js
;[
  {
    message: [{ type: "text", data: "第一条消息" }],
    summary: "第一条消息",
    time: 1755404500,
    user: { id: "20002", name: "Alice" },
  },
  {
    message: [{ type: "text", data: "第二条消息" }],
    summary: "第二条消息",
    time: 1755404510,
    user: { id: "30003", name: "Bob" },
  },
]
```

:::

### `sendPoke` 发送戳一戳

::: tabs

@tab 定义

| 参数名 | 类型              | 描述                                      |
| ------ | ----------------- | ----------------------------------------- |
| scene  | `user` \| `group` | 发送场景                                  |
| id     | string            | 会话用户 ID 或群 ID                       |
| tid    | string            | 被戳目标用户 ID（私聊时通常与 `id` 相同） |

返回参数：无

@tab 示例

```js
{
  scene: "group",
  id: "789000",
  tid: "20002"
}
```

:::

### `setReaction` 添加消息表情回应

::: tabs

@tab 定义

| 参数名 | 类型                           | 描述                                                       |
| ------ | ------------------------------ | ---------------------------------------------------------- |
| type   | `message` \| `user` \| `group` | 定位方式（`message` 按消息 ID；`user`/`group` 配合 `seq`） |
| id     | string                         | 消息 ID、用户 ID 或群 ID                                   |
| eid    | string                         | 表情 ID                                                    |
| etype? | number                         | 表情类型（如系统表情 `1`、Emoji `2`）                      |
| seq?   | number                         | 消息序列号（当 `type` 为 `user` 或 `group` 时使用）        |

返回参数：无

@tab 示例

```js
{
  type: "message",
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  eid: "14",
  etype: 1
}
```

:::

### `delReaction` 取消消息表情回应

::: tabs

@tab 定义

| 参数名 | 类型                           | 描述                                                       |
| ------ | ------------------------------ | ---------------------------------------------------------- |
| type   | `message` \| `user` \| `group` | 定位方式（`message` 按消息 ID；`user`/`group` 配合 `seq`） |
| id     | string                         | 消息 ID、用户 ID 或群 ID                                   |
| eid    | string                         | 表情 ID                                                    |
| etype? | number                         | 表情类型                                                   |
| seq?   | number                         | 消息序列号                                                 |

返回参数：无

@tab 示例

```js
{
  type: "message",
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B",
  eid: "14",
  etype: 1
}
```

:::

### `sendUserLike` 用户资料卡点赞

::: tabs

@tab 定义

| 参数名 | 类型   | 描述        |
| ------ | ------ | ----------- |
| id     | string | 目标用户 ID |
| times  | number | 点赞次数    |

返回参数：无

@tab 示例

```js
{
  id: "20002",
  times: 10
}
```

:::

### `addUserBack` 回添单向好友

::: tabs

@tab 定义

| 参数名 | 类型   | 描述         |
| ------ | ------ | ------------ |
| id     | string | 目标用户 ID  |
| seq    | number | 请求序列号   |
| remark | string | 好友备注名称 |

返回参数：无

@tab 示例

```js
{
  id: "20002",
  seq: 1024,
  remark: "Alice"
}
```

:::

### `searchUserSameGroup` 查询共同群列表

::: tabs

@tab 定义

| 参数名 | 类型   | 描述        |
| ------ | ------ | ----------- |
| id     | string | 目标用户 ID |

返回参数：[群信息](../struct/contact.md#群信息)`[]`

@tab 示例

```js
{
  id: "20002"
}
```

@tab 响应

```js
;[
  {
    id: "789000",
    name: "开发交流群",
    whole_mute: false,
  },
]
```

:::

## 群公告管理

| 方法名                 | 请求参数                                         | 返回参数                                    | 描述                               |
| ---------------------- | ------------------------------------------------ | ------------------------------------------- | ---------------------------------- |
| `getGroupAnnounceList` | `{ id: string }`                                 | `{ id, time, gid, uid, content, image? }[]` | 获取指定群的群公告列表             |
| `sendGroupAnnounce`    | `{ id: string, content: string, image?: IFile }` | 无                                          | 发布群公告（可选附带图片文件结构） |
| `delGroupAnnounce`     | `{ id: string, gid: string }`                    | 无                                          | 删除群 `gid` 中指定公告 `id`       |

### `getGroupAnnounceList` 获取群公告列表

::: tabs

@tab 定义

| 参数名 | 类型   | 描述  |
| ------ | ------ | ----- |
| id     | string | 群 ID |

返回参数：`{ id: string, time: number, gid: string, uid: string, content: string, image?: IFile }[]`

@tab 示例

```js
{
  id: "789000"
}
```

@tab 响应

```js
;[
  {
    id: "announce_01",
    time: 1755404000,
    gid: "789000",
    uid: "20002",
    content: "欢迎加入开发交流群，请先阅读群规。",
  },
]
```

:::

### `sendGroupAnnounce` 发布群公告

::: tabs

@tab 定义

| 参数名  | 类型                                              | 描述               |
| ------- | ------------------------------------------------- | ------------------ |
| id      | string                                            | 群 ID              |
| content | string                                            | 公告正文内容       |
| image?  | [媒体文件消息](../struct/message.md#媒体文件消息) | 可选附带的公告配图 |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  content: "本周五晚进行版本维护。"
}
```

:::

### `delGroupAnnounce` 删除群公告

::: tabs

@tab 定义

| 参数名 | 类型   | 描述    |
| ------ | ------ | ------- |
| id     | string | 公告 ID |
| gid    | string | 群 ID   |

返回参数：无

@tab 示例

```js
{
  id: "announce_01",
  gid: "789000"
}
```

:::

## 群文件系统（Group FS）

| 方法名               | 请求参数                                                              | 返回参数             | 描述                         |
| -------------------- | --------------------------------------------------------------------- | -------------------- | ---------------------------- |
| `getGroupFSDf`       | `{ id: string }`                                                      | 未知（空间统计对象） | 获取群文件空间容量与使用情况 |
| `getGroupFSStat`     | `{ id: string, fid: string }`                                         | 未知（文件元信息）   | 获取指定群文件或目录状态     |
| `getGroupFSDir`      | `{ id: string, pid?: string, start?: number, limit?: number }`        | 未知（目录项列表）   | 列出群文件目录内容           |
| `addGroupFSDir`      | `{ id: string, name: string }`                                        | 未知                 | 在群文件根目录新建文件夹     |
| `delGroupFSFile`     | `{ id: string, fid: string }`                                         | 无                   | 删除指定群文件或目录         |
| `renameGroupFSFile`  | `{ id: string, fid: string, name: string }`                           | 无                   | 重命名群文件或文件夹         |
| `moveGroupFSFile`    | `{ id: string, fid: string, pid: string }`                            | 无                   | 移动群文件至目标目录 `pid`   |
| `uploadGroupFSFile`  | `{ id: string, file: string \| Buffer, pid?: string, name?: string }` | 未知                 | 上传文件至群文件系统         |
| `forwardGroupFSFile` | `{ id: string, fid: unknown \| string, pid?: string, name?: string }` | 未知                 | 转存群文件                   |
| `getGroupFSFile`     | `{ id: string, fid: string }`                                         | `{ url: string }`    | 获取群文件下载链接           |

### `getGroupFSDf` 获取群文件空间统计

::: tabs

@tab 定义

| 参数名 | 类型   | 描述  |
| ------ | ------ | ----- |
| id     | string | 群 ID |

返回参数：空间容量与文件计数对象（`unknown`）

@tab 示例

```js
{
  id: "789000"
}
```

@tab 响应

```js
{
  total: 10737418240,
  used: 52428800,
  free: 10684989440,
  file_count: 12,
  max_file_count: 10000
}
```

:::

### `getGroupFSStat` 获取群文件或目录属性

::: tabs

@tab 定义

| 参数名 | 类型   | 描述          |
| ------ | ------ | ------------- |
| id     | string | 群 ID         |
| fid    | string | 文件或目录 ID |

返回参数：群文件或目录元信息对象（`GfsFileStat | GfsDirStat`）

@tab 示例

```js
{
  id: "789000",
  fid: "/eb93a012-3456-4789-abcd-ef0123456789"
}
```

@tab 响应

```js
{
  fid: "/eb93a012-3456-4789-abcd-ef0123456789",
  pid: "/",
  name: "release-v1.0.zip",
  user_id: "20002",
  create_time: 1755404100,
  modify_time: 1755404100,
  is_dir: false,
  size: 1048576,
  busid: 102,
  md5: "d41d8cd98f00b204e9800998ecf8427e",
  sha1: "da39a3ee5e6b4b0d3255bfef95601890afd80709",
  duration: 0,
  download_times: 5
}
```

:::

### `getGroupFSDir` 列出群文件目录内容

::: tabs

@tab 定义

| 参数名 | 类型   | 描述                          |
| ------ | ------ | ----------------------------- |
| id     | string | 群 ID                         |
| pid?   | string | 目录 ID（缺省为根目录 `"/"`） |
| start? | number | 起始偏移量（默认 `0`）        |
| limit? | number | 单次返回上限（默认 `100`）    |

返回参数：群文件与目录元信息数组（`(GfsFileStat | GfsDirStat)[]`）

@tab 示例

```js
{
  id: "789000",
  pid: "/",
  start: 0,
  limit: 20
}
```

@tab 响应

```js
;[
  {
    fid: "/dir_docs",
    pid: "/",
    name: "项目文档",
    user_id: "20002",
    create_time: 1755404000,
    modify_time: 1755404000,
    is_dir: true,
    file_count: 3,
  },
]
```

:::

### `addGroupFSDir` 新建群文件夹

::: tabs

@tab 定义

| 参数名 | 类型   | 描述       |
| ------ | ------ | ---------- |
| id     | string | 群 ID      |
| name   | string | 新文件夹名 |

返回参数：新建目录的元信息对象（`GfsDirStat`）

@tab 示例

```js
{
  id: "789000",
  name: "构建产物"
}
```

@tab 响应

```js
{
  fid: "/dir_artifacts",
  pid: "/",
  name: "构建产物",
  user_id: "10001",
  create_time: 1755404200,
  modify_time: 1755404200,
  is_dir: true,
  file_count: 0
}
```

:::

### `delGroupFSFile` 删除群文件或目录

::: tabs

@tab 定义

| 参数名 | 类型   | 描述          |
| ------ | ------ | ------------- |
| id     | string | 群 ID         |
| fid    | string | 文件或目录 ID |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  fid: "/eb93a012-3456-4789-abcd-ef0123456789"
}
```

:::

### `renameGroupFSFile` 重命名群文件或目录

::: tabs

@tab 定义

| 参数名 | 类型   | 描述          |
| ------ | ------ | ------------- |
| id     | string | 群 ID         |
| fid    | string | 文件或目录 ID |
| name   | string | 新名称        |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  fid: "/eb93a012-3456-4789-abcd-ef0123456789",
  name: "release-v1.1.zip"
}
```

:::

### `moveGroupFSFile` 移动群文件

::: tabs

@tab 定义

| 参数名 | 类型   | 描述        |
| ------ | ------ | ----------- |
| id     | string | 群 ID       |
| fid    | string | 文件 ID     |
| pid    | string | 目标目录 ID |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  fid: "/eb93a012-3456-4789-abcd-ef0123456789",
  pid: "/dir_artifacts"
}
```

:::

### `uploadGroupFSFile` 上传群文件

::: tabs

@tab 定义

| 参数名 | 类型             | 描述                         |
| ------ | ---------------- | ---------------------------- |
| id     | string           | 群 ID                        |
| file   | string \| Buffer | 本地文件路径或文件二进制数据 |
| pid?   | string           | 目标目录 ID（默认 `"/"`）    |
| name?  | string           | 显示文件名                   |

返回参数：上传后的群文件元信息对象（`GfsFileStat`）

@tab 示例

```js
{
  id: "789000",
  file: "/tmp/manual.pdf",
  pid: "/dir_docs",
  name: "manual.pdf"
}
```

@tab 响应

```js
{
  fid: "/f81d4fae-7dec-11d0-a765-00a0c91e6bf6",
  pid: "/dir_docs",
  name: "manual.pdf",
  user_id: "10001",
  create_time: 1755404300,
  modify_time: 1755404300,
  is_dir: false,
  size: 204800,
  busid: 102,
  md5: "5d41402abc4b2a76b9719d911017c592",
  sha1: "aaf4c61ddcc5e8a2dabede0f3b482cd9aea9434d",
  duration: 0,
  download_times: 0
}
```

:::

### `forwardGroupFSFile` 转存群文件

::: tabs

@tab 定义

| 参数名 | 类型              | 描述                      |
| ------ | ----------------- | ------------------------- |
| id     | string            | 目标群 ID                 |
| fid    | unknown \| string | 源文件 ID                 |
| pid?   | string            | 目标目录 ID（默认 `"/"`） |
| name?  | string            | 转存后的文件名            |

返回参数：转存后的群文件元信息对象（`GfsFileStat`）

@tab 示例

```js
{
  id: "789000",
  fid: "/eb93a012-3456-4789-abcd-ef0123456789",
  pid: "/",
  name: "shared-release.zip"
}
```

@tab 响应

```js
{
  fid: "/1b4e28ba-2fa1-11d2-883f-0016d3cca427",
  pid: "/",
  name: "shared-release.zip",
  user_id: "10001",
  create_time: 1755404350,
  modify_time: 1755404350,
  is_dir: false,
  size: 1048576,
  busid: 102,
  md5: "d41d8cd98f00b204e9800998ecf8427e",
  sha1: "da39a3ee5e6b4b0d3255bfef95601890afd80709",
  duration: 0,
  download_times: 0
}
```

:::

### `getGroupFSFile` 获取群文件下载链接

::: tabs

@tab 定义

| 参数名 | 类型   | 描述    |
| ------ | ------ | ------- |
| id     | string | 群 ID   |
| fid    | string | 文件 ID |

返回参数：`{ url: string }`

@tab 示例

```js
{
  id: "789000",
  fid: "/eb93a012-3456-4789-abcd-ef0123456789"
}
```

@tab 响应

```js
{
  url: "https://example.com/gfs/download/eb93a012-3456-4789-abcd-ef0123456789"
}
```

:::

## 群精华、设置与签到

| 方法名                   | 请求参数                                                           | 返回参数 | 描述                                                      |
| ------------------------ | ------------------------------------------------------------------ | -------- | --------------------------------------------------------- |
| `addGroupEssence`        | `{ id: string, seq?: number, rand?: number }`                      | 无       | 设为群精华消息（传 `seq` 时 `id` 为群 ID，否则为消息 ID） |
| `delGroupEssence`        | `{ id: string, seq?: number, rand?: number }`                      | 无       | 移出群精华消息                                            |
| `setReaded`              | `{ id: string, seq?: number, time?: number }`                      | 无       | 标记消息已读                                              |
| `setMessageRate`         | `{ id: string, times: number }`                                    | 无       | 设置群消息发言频率限制                                    |
| `setGroupJoinType`       | `{ id: string, type: string, question?: string, answer?: string }` | 无       | 设置加群验证方式与问题答案                                |
| `getGroupAtAllRemainder` | `{ id: string }`                                                   | `number` | 获取群内剩余 `@全体成员` 可用次数                         |
| `sendGroupUserInvite`    | `{ id: string, uid: string }`                                      | 无       | 邀请好友 `uid` 加入群 `id`                                |
| `sendGroupSign`          | `{ id: string }`                                                   | 无       | 执行群打卡/签到                                           |

### `addGroupEssence` 设为群精华消息

::: tabs

@tab 定义

| 参数名 | 类型   | 描述                                       |
| ------ | ------ | ------------------------------------------ |
| id     | string | 消息 ID（若同时传入 `seq`，则此处为群 ID） |
| seq?   | number | 消息序列号                                 |
| rand?  | number | 消息随机数                                 |

返回参数：无

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

:::

### `delGroupEssence` 移出群精华消息

::: tabs

@tab 定义

| 参数名 | 类型   | 描述                                       |
| ------ | ------ | ------------------------------------------ |
| id     | string | 消息 ID（若同时传入 `seq`，则此处为群 ID） |
| seq?   | number | 消息序列号                                 |
| rand?  | number | 消息随机数                                 |

返回参数：无

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

:::

### `setReaded` 标记消息已读

::: tabs

@tab 定义

| 参数名 | 类型   | 描述                         |
| ------ | ------ | ---------------------------- |
| id     | string | 消息 ID 或群 ID              |
| seq?   | number | 已读到的消息序列号           |
| time?  | number | 已读到的消息 Unix 时间戳(秒) |

返回参数：无

@tab 示例

```js
{
  id: "01K2V46ZV3FDCGY5FDWPGCHT1B"
}
```

:::

### `setMessageRate` 设置群消息发言频率限制

::: tabs

@tab 定义

| 参数名 | 类型   | 描述                   |
| ------ | ------ | ---------------------- |
| id     | string | 群 ID                  |
| times  | number | 每分钟允许发言次数限制 |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  times: 15
}
```

:::

### `setGroupJoinType` 设置加群验证方式

::: tabs

@tab 定义

| 参数名    | 类型   | 描述         |
| --------- | ------ | ------------ |
| id        | string | 群 ID        |
| type      | string | 加群验证类型 |
| question? | string | 验证问题     |
| answer?   | string | 验证答案     |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  type: "question",
  question: "本项目使用的协议名称是？",
  answer: "Philia"
}
```

:::

### `getGroupAtAllRemainder` 获取剩余 `@全体成员` 次数

::: tabs

@tab 定义

| 参数名 | 类型   | 描述  |
| ------ | ------ | ----- |
| id     | string | 群 ID |

返回参数：`number`

@tab 示例

```js
{
  id: "789000"
}
```

@tab 响应

```js
10
```

:::

### `sendGroupUserInvite` 邀请好友加入群聊

::: tabs

@tab 定义

| 参数名 | 类型   | 描述          |
| ------ | ------ | ------------- |
| id     | string | 群 ID         |
| uid    | string | 被邀请好友 ID |

返回参数：无

@tab 示例

```js
{
  id: "789000",
  uid: "20002"
}
```

:::

### `sendGroupSign` 群打卡签到

::: tabs

@tab 定义

| 参数名 | 类型   | 描述  |
| ------ | ------ | ----- |
| id     | string | 群 ID |

返回参数：无

@tab 示例

```js
{
  id: "789000"
}
```

:::

## 漫游表情、好友分组、凭证与底层透传

| 方法名                                                                    | 请求参数                                                | 返回参数                           | 描述                                       |
| ------------------------------------------------------------------------- | ------------------------------------------------------- | ---------------------------------- | ------------------------------------------ |
| `getRoamingStamp`                                                         | `{ refresh?: boolean }` 或无                            | `string[]`                         | 获取漫游收藏表情链接列表                   |
| `delRoamingStamp`                                                         | `{ id: string \| string[] }`                            | 无                                 | 删除指定漫游表情                           |
| `addUserClass`                                                            | `{ name: string }`                                      | 无                                 | 新增好友分组                               |
| `delUserClass`                                                            | `{ name: string \| number }`                            | 无                                 | 删除好友分组                               |
| `renameUserClass`                                                         | `{ name: string \| number, new_name: string }`          | 无                                 | 重命名好友分组                             |
| `setUserClass`                                                            | `{ name: string \| number, id: string }`                | 无                                 | 将好友移动至指定分组                       |
| `getImageOCR`                                                             | `{ image: Image }`                                      | 未知                               | 调用平台图片 OCR 文字识别                  |
| `getSelfCookie`                                                           | `{ domain?: string }` 或无                              | `string \| Record<string, string>` | 获取当前登录态 Cookie                      |
| `getSelfCSRFToken`                                                        | 无                                                      | `number`                           | 获取当前登录态 CSRF Token（`bkn`）         |
| `writeUni` / `sendOidb` / `sendPacket` / `sendUni` / `sendOidbSvcTrpcTcp` | `unknown[]`                                             | `void` / `Buffer` / `unknown`      | 底层协议原始数据包透传（仅直连协议端支持） |
| `_sendFile`                                                               | `{ scene: "user" \| "group", id: string, data: IFile }` | `unknown`                          | 内部隐藏文件直发接口（`API.Hide`）         |

### `getRoamingStamp` 获取漫游表情列表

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
;["https://example.com/stamp/001.png", "https://example.com/stamp/002.gif"]
```

:::

### `delRoamingStamp` 删除漫游表情

::: tabs

@tab 定义

| 参数名 | 类型               | 描述                       |
| ------ | ------------------ | -------------------------- |
| id     | string \| string[] | 要删除的漫游表情 ID 或数组 |

返回参数：无

@tab 示例

```js
{
  id: ["stamp_001"]
}
```

:::

### `addUserClass` 新增好友分组

::: tabs

@tab 定义

| 参数名 | 类型   | 描述       |
| ------ | ------ | ---------- |
| name   | string | 新分组名称 |

返回参数：无

@tab 示例

```js
{
  name: "开发协作"
}
```

:::

### `delUserClass` 删除好友分组

::: tabs

@tab 定义

| 参数名 | 类型             | 描述              |
| ------ | ---------------- | ----------------- |
| name   | string \| number | 分组名称或分组 ID |

返回参数：无

@tab 示例

```js
{
  name: "开发协作"
}
```

:::

### `renameUserClass` 重命名好友分组

::: tabs

@tab 定义

| 参数名   | 类型             | 描述              |
| -------- | ---------------- | ----------------- |
| name     | string \| number | 原分组名或分组 ID |
| new_name | string           | 新分组名称        |

返回参数：无

@tab 示例

```js
{
  name: "开发协作",
  new_name: "核心成员"
}
```

:::

### `setUserClass` 移动好友至指定分组

::: tabs

@tab 定义

| 参数名 | 类型             | 描述                |
| ------ | ---------------- | ------------------- |
| name   | string \| number | 目标分组名或分组 ID |
| id     | string           | 好友用户 ID         |

返回参数：无

@tab 示例

```js
{
  name: "核心成员",
  id: "20002"
}
```

:::

### `getImageOCR` 图片 OCR 文字识别

::: tabs

@tab 定义

| 参数名 | 类型                                              | 描述             |
| ------ | ------------------------------------------------- | ---------------- |
| image  | [媒体文件消息](../struct/message.md#媒体文件消息) | 待识别图片消息段 |

返回参数：平台 OCR 识别结果对象（`unknown`）

@tab 示例

```js
{
  image: {
    type: "image",
    name: "doc.png",
    data: "url",
    url: "https://example.com/images/doc.png"
  }
}
```

@tab 响应

```js
{
  texts: [
    {
      text: "Philia Protocol Specification",
      confidence: 99
    }
  ],
  language: "zh-CN"
}
```

:::

### `getSelfCookie` 获取登录态 Cookie

::: tabs

@tab 定义

| 参数名  | 类型   | 描述                                         |
| ------- | ------ | -------------------------------------------- |
| domain? | string | 指定目标域名（缺省返回全部域名 Cookie 字典） |

请求参数可为空（`undefined`）。

返回参数：`string | Record<string, string>`

@tab 示例

```js
{
  domain: "qun.qq.com"
}
```

@tab 响应

```js
"uin=o10001; skey=@exampleToken"
```

:::

### `getSelfCSRFToken` 获取登录态 CSRF Token

::: tabs

@tab 定义

请求参数：无

返回参数：`number`

@tab 示例

```js
undefined // 无请求参数
```

@tab 响应

```js
123456789
```

:::

### `writeUni` 发送单向底层数据包

::: tabs

@tab 定义

| 参数名 | 类型        | 描述                 |
| ------ | ----------- | -------------------- |
| args   | `unknown[]` | 底层协议透传参数元组 |

返回参数：无

@tab 示例

```js
;["MessageSvc.PbSendMsg", "<Buffer 08 01>"]
```

:::

### `sendOidb` / `sendPacket` / `sendUni` / `sendOidbSvcTrpcTcp` 发送底层协议包并等待响应

::: tabs

@tab 定义

| 方法名               | 请求参数    | 返回参数  | 描述                       |
| -------------------- | ----------- | --------- | -------------------------- |
| `sendOidb`           | `unknown[]` | `Buffer`  | 发送 OIDB 数据包并返回响应 |
| `sendPacket`         | `unknown[]` | `Buffer`  | 发送原始协议数据包         |
| `sendUni`            | `unknown[]` | `Buffer`  | 发送 Uni 数据包并返回响应  |
| `sendOidbSvcTrpcTcp` | `unknown[]` | `unknown` | 发送 OIDB TRPC 数据包      |

@tab 示例

```js
;["OidbSvc.0x88d_0", "<Buffer 08 00>"]
```

@tab 响应

```js
"<Buffer 08 00 10 00>"
```

:::

### `_sendFile` 内部文件直发接口

::: tabs

@tab 定义

| 参数名 | 类型                                              | 描述                |
| ------ | ------------------------------------------------- | ------------------- |
| scene  | `user` \| `group`                                 | 发送场景            |
| id     | string                                            | 目标用户 ID 或群 ID |
| data   | [媒体文件消息](../struct/message.md#媒体文件消息) | 待发送的文件消息段  |

返回参数：平台文件上传结果（`unknown`）

@tab 示例

```js
{
  scene: "group",
  id: "789000",
  data: {
    type: "file",
    name: "archive.zip",
    data: "path",
    path: "/tmp/archive.zip"
  }
}
```

@tab 响应

```js
{
  fid: "/eb93a012-3456-4789-abcd-ef0123456789",
  name: "archive.zip",
  size: 1048576
}
```

:::
