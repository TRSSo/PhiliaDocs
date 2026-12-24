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

- **TypeScript 交互终端**（启动时切换至 `Project/TTY`，若无 `config.yml` 会交互引导配置通信参数；可在菜单中选择「设置 → 保存配置」，按 `Ctrl+C` 收到 `SIGINT` 时会清理临时 `config.yml`）：
  ```sh
  node . tty
  ```
- **Rust 交互终端或单次脚本触发**：
  ```sh
  # 进入交互式标准输入循环（输入 exit 或 quit 退出）
  philia-rs tty --dir Project/TTY

  # 发送单条消息后立即退出（适合自动化脚本与 CI）
  philia-rs tty --dir Project/TTY --once "/echo hello"
  ```

## 默认会话与目录结构

TTY 启动后默认在工作目录（默认 `Project/TTY`）下维护以下目录：

- `data/`：持久化保存收发消息中涉及的媒体与文件数据。
- `temp/`：保存通过 `uploadCacheFile` 上传的临时缓存文件（调用 `clearCache` 时自动清空重建）。

默认虚拟实体信息（TypeScript 与 Rust 一致）：

- 机器人自身（`self`）：`{ id: "tty", name: "终端" }`
- 终端用户（`user`）：`{ id: "tty_user", name: "终端用户" }`
- 终端群组（`group`）：`{ id: "tty_group", name: "终端" }`

支持私聊与群聊消息收发模拟、历史消息回溯（`getChatHistory` / `getMsg`）及撤回（`delMsg`）。

::: tip 跨语言联调支持
`node . tty` 与 `philia-rs tty` 均可直接用于跨语言调试：Rust `PhiliaEvent` 会自动将浮点秒时间戳向下取整规范化为 `i64` 整数秒，本地 Socket（Linux `\0` 抽象套接字、`unix://`、Windows 命名管道、macOS UDS）、`tcp://` 与 `WebSocket` 均可无缝连接。
:::

## 媒体文件落盘转换

当应用端向 TTY 发送包含媒体或文件的消息段（`file`、`image`、`voice`、`audio`、`video`）时，TTY 会自动处理全部 4 种数据载体并将文件落盘至 `data/` 目录以便开发者直接检查产物：

- `binary`：支持 `base64://` 前缀字符串（及 TypeScript 内的二进制 `Buffer`）解码写入。
- `path`：支持本地路径及 `file://` URI 读取复制。
- `id`：通过 `getFile` 解析已缓存的媒体 ID 并落盘。
- `url`：拉取远程链接文件写入 `data/` 并在终端输出可读摘要。
