---
title: TTY 终端实现端
icon: code
order: 4
category:
  - 开发指南
  - 应用协议
  - 实现端
---

内置 TTY 实现端（TypeScript 位于 `src/protocol/tty`，Rust 位于 `philia-protocol::tty`）无需连接任何外部聊天平台，直接在本地终端模拟完整的聊天会话与协议 API，适合插件本地快速调试、自动化冒烟测试与协议学习。

## 启动方式

- **TypeScript 交互终端**：
  ```sh
  node . tty
  ```
- **Rust 交互终端或单次脚本触发**：
  ```sh
  # 进入交互式标准输入循环
  philia-rs tty --dir Project/TTY

  # 发送单条消息后立即退出（适合自动化脚本与 CI）
  philia-rs tty --dir Project/TTY --once "/echo hello"
  ```

## 默认会话与目录结构

TTY 启动后默认在工作目录（默认 `Project/TTY`）下维护以下目录：

- `data/`：持久化保存收发消息中涉及的媒体与文件数据。
- `temp/`：保存通过 `uploadCacheFile` 上传的临时缓存文件（调用 `clearCache` 时自动清空重建）。

默认虚拟实体信息：

- 机器人自身：`{ id: "philia", name: "菲莉娅" }`（或对应终端配置）
- 终端用户与群组：`id: "tty"`，支持私聊与群聊消息收发模拟、历史消息回溯（`getChatHistory` / `getMsg`）及撤回（`delMsg`）。

## 媒体文件落盘转换

当应用端向 TTY 发送包含媒体或文件的消息段（`file`、`image`、`voice`、`audio`、`video`）时，TTY 会自动处理全部 4 种数据载体并将文件落盘至 `data/` 目录以便开发者直接检查产物：

- `binary`：支持原始二进制 `Buffer` 以及 `base64://` 前缀字符串解码写入。
- `path`：支持本地路径及 `file://` URI 读取复制。
- `id`：从已缓存的媒体 ID 解析文件。
- `url`：拉取或记录外部链接并在终端输出可读摘要。
