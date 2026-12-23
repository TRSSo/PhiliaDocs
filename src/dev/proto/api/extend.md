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

## 群公告管理

| 方法名                 | 请求参数                                         | 返回参数                                    | 描述                               |
| ---------------------- | ------------------------------------------------ | ------------------------------------------- | ---------------------------------- |
| `getGroupAnnounceList` | `{ id: string }`                                 | `{ id, time, gid, uid, content, image? }[]` | 获取指定群的群公告列表             |
| `sendGroupAnnounce`    | `{ id: string, content: string, image?: IFile }` | 无                                          | 发布群公告（可选附带图片文件结构） |
| `delGroupAnnounce`     | `{ id: string, gid: string }`                    | 无                                          | 删除群 `gid` 中指定公告 `id`       |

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
