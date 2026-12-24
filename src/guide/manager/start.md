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
2. 子进程首先切换到该项目目录，初始化本地管理套接字（`<项目目录>/Manager`）并并发执行管理端与业务项目的启动流程。
3. TUI 轮询等待本地 `Manager` Socket RPC 就绪（最多等待约 15 秒）；确认启动成功后，调用 `closeConsole` 关闭子进程控制台标准输入输出流并转入后台运行，退出 TUI 不会中断已启动的项目。
4. 若子进程在就绪前异常退出或超时，管理器会自动清理残留进程并在界面展示退出码。

## 前台启动与命令行运行

排查连接或插件问题时，可使用前台模式直接在当前终端输出实时日志（按 `Ctrl+C` 即可优雅停止）：

- **TUI 前台启动**：在项目菜单中选择「前台」。
- **TypeScript CLI 直接启动**：
  ```sh
  node . run Project/Impl/NapCat
  ```
- **Rust TUI / 后台守护 / 前台启动与配置自检**：
  ```sh
  philia-rs tui
  philia-rs check Project/Impl/NapCat/config.yml
  philia-rs start Project/Impl/NapCat
  philia-rs stop Project/Impl/NapCat
  philia-rs run Project/Impl/NapCat --dry-run

  # 直接启动基于 philia-rs-app-template 编译的独立插件应用（支持 PHILIA_LOG / RUST_LOG 控制日志等级）
  PHILIA_LOG=info ./philia-rs-app-template run Project/App/Template
  ```

::: tip 跨语言启动顺序提示
TypeScript 的 `Client` 角色启动时若对端尚未监听，会在后台自动退避重连；Rust 运行时（`philia-rs` 与 `philia-rs-app-template`）的 `Client` 角色在首次启动阶段会校验初始握手（连接建立后运行期断线会自动后台重连并重新订阅事件）。因此首次启动 Rust `Client` 时，请**先启动 `role: Server` 一端**。
:::

## 启动回滚机制

当项目在启动过程中遇到端口被占用、上游地址不可达或配置校验失败时，运行时会自动回滚并关闭当前项目已部分开启的 RPC 服务、连接客户端与本地管理监听，避免出现半启动状态或句柄泄漏。
