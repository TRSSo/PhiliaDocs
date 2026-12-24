---
title: 启动项目
icon: lightbulb
order: 3
category:
  - 使用指南
---

## 功能介绍

用于启动一个项目的实例。正常启动为后台守护进程模式，同时提供前台启动模式用于开发调试。

## 后台启动（TUI 默认）

在 `node . tui` 中选择项目并执行「启动」时：

1. 管理器以独立子进程（detached）启动 `bin/run` 加载目标项目。
2. 子进程首先初始化本地管理套接字（`<项目目录>/Manager`）并执行协议端与 Philia RPC 启动流程。
3. TUI 轮询等待本地 `Manager` Socket RPC 就绪（最多等待约 15 秒）；确认启动成功后，子进程自动关闭控制台标准输入输出流并转入后台运行，退出 TUI 不会中断已启动的项目。
4. 若子进程在就绪前异常退出或超时，管理器会自动清理残留进程并在界面展示错误日志。

## 前台启动与命令行运行

排查连接或插件问题时，可使用前台模式直接在当前终端输出实时日志（按 `Ctrl+C` 即可优雅停止）：

- **TUI 前台启动**：在项目菜单中选择「前台启动」。
- **TypeScript CLI 直接启动**：
  ```sh
  node . run Project/Impl/NapCat
  ```
- **Rust CLI 直接启动 / 配置自检**：
  ```sh
  philia-rs check Project/Impl/NapCat/config.yml
  philia-rs run Project/Impl/NapCat
  philia-rs run Project/Impl/NapCat --dry-run
  ```

## 启动回滚机制

当项目在启动过程中遇到端口被占用、上游地址不可达或配置校验失败时，运行时会自动回滚并关闭当前项目已部分开启的 RPC 服务、连接客户端与本地管理监听，避免出现半启动状态或句柄泄漏。
