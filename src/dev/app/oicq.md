---
title: OICQ 兼容层
icon: code
order: 3
category:
  - 开发指南
  - 应用协议
  - 应用端
---

内置 OICQ 兼容层（TypeScript 位于 `src/protocol/oicq`，Rust 位于 `philia-oicq`）在 Philia 标准 API 与事件之上封装了与 `oicq` / `icqq` 高度一致的对象模型和事件体系，方便既有机器人框架与插件低成本接入 Philia。

## 核心对象模型

- **`Client`（客户端实例）**：
  - 维护好友映射表 `fl`、群映射表 `gl` 与群成员嵌套映射表 `gml`。
  - 提供 `pickUser(uid)` / `pickFriend(uid)`、`pickGroup(gid)`、`pickMember(gid, uid)` 快速构造操作句柄。
  - 提供 `sendPrivateMsg`、`sendGroupMsg`、`deleteMsg`、`getMsg`、`getForwardMsg`、`makeForwardMsg` 等常用顶层方法。
- **`User` / `Friend`、`Group`、`Member`**：
  - 支持面向对象调用，例如 `group.sendMsg(...)`、`group.muteAll(true)`、`group.muteMember(uid, duration)`、`group.kickMember(uid)`、`group.pokeMember(uid)`、`member.setCard(...)`、`member.setTitle(...)`、`friend.thumbUp(times)`。
- **`Gfs`（群文件系统封装）**：
  - 通过 `group.fs` 访问，封装 `df()`、`stat(fid)`、`dir(pid, start, limit)`、`mkdir(name)`、`rm(fid)`、`rename(fid, name)`、`mv(fid, pid)`、`upload(file, pid, name)`、`forward(file)` 与 `download(fid)`；当底层实现端未提供专有群文件上传接口时，自动回退至通用文件消息发送。

## 消息元素与 `segment` 构造器

内置 `segment` 工厂方法与 20 余种 OICQ 消息元素双向转换器（涵盖 `text`、`at`、`reply`、`image`、`record`、`video`、`file`、`face`、`bface`、`sface`、`mface`、`rps`、`dice`、`poke`、`json`、`xml`、`markdown`、`button`、`music`、`location`、`share` 等），并在收到的 `PrivateMessage` / `GroupMessage` 事件对象上自动填充 `atme`、`atall`、`raw_message`、`sender` 以及 `toCqcode()` 辅助方法。

## 多级点分事件冒泡

OICQ 兼容层还原了按 `.` 分层的事件派发机制，单条事件会从最具体的子路径逐级向上冒泡触发监听器：

- 群聊普通消息依次触发：`message.group.normal` → `message.group` → `message`
- 私聊消息依次触发：`message.private.friend` → `message.private` → `message`
- 通知与请求事件同理依次触发：`notice.group.increase` → `notice.group` → `notice`、`request.group.add` → `request.group` → `request`
