---
title: Rust 实现 (philia-rs)
icon: lightbulb
order: 3
category:
  - 使用指南
---

`TRSSo/philia-rs` 是 Philia 标准与运行时的官方 Rust 实现（Rust Edition 2024），与 TypeScript 实现（`TRSSo/Philia`）保持二进制帧格式、RPC 握手协商及 `config.yml` 项目配置兼容，可混合部署或独立运行。

::: tip
如需编写自定义 Rust 应用端插件，可直接使用官方应用端模板 [`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template)，详见 [安装插件](./plugin.md#rust-插件模板-philia-rs-app-template) 与 [Rust 应用与插件开发](../../dev/app/rust.md)。
:::

## 环境要求

- [Rust](https://www.rust-lang.org/tools/install) 工具链（需支持 Edition 2024，推荐最新 `stable`）
- [Git](https://git-scm.com/downloads)

## 获取与编译

### 预编译二进制

可前往 [GitHub Releases](https://github.com/TRSSo/philia-rs/releases) 直接下载对应平台构建产物（`philia-rs-windows-x64.exe`、`philia-rs-macos-arm64`、`philia-rs-linux-x64`、`philia-rs-linux-arm64`）。

### 源码编译

```sh
git clone https://github.com/TRSSo/philia-rs
cd philia-rs
cargo build --release
```

编译完成后，可执行文件位于 `target/release/philia-rs`。开发与校验命令如下：

```sh
cargo fmt --all --check
cargo clippy -r --workspace --all-targets -- -D warnings
cargo test -r --workspace
```

## 工作区结构

`philia-rs` 采用 Cargo Workspace 模块化拆分，便于按需引入独立协议库或直接运行完整宿主：

| Crate             | 说明                                                                                                |
| ----------------- | --------------------------------------------------------------------------------------------------- |
| `philia-rs`       | 顶层聚合库与 `philia-rs` 命令行二进制入口                                                           |
| `philia-util`     | 公共错误类型、ULID、模式匹配（`ModeMatch`）及字节/摘要辅助工具                                      |
| `philia-connect`  | Socket（UDS / TCP / 4GB 分片）、WebSocket、HTTP（`202` 异步轮询）RPC 通信层                         |
| `philia-protocol` | 通用应用协议结构体、API 客户端/分发器（`RpcApiClient` / `dispatch_api_call`）、事件路由与 `TtyImpl` |
| `philia-onebot`   | OneBot v11 实现端适配器、应用端桥接服务与单遍安全 CQ 码编解码器                                     |
| `philia-milky`    | Milky 1.3 HTTP API + `/event` WebSocket 客户端及双向协议转换器                                      |
| `philia-oicq`     | OICQ / ICQQ 兼容层客户端、联系人/群文件系统（`Gfs`）、消息段与多级事件冒泡                          |
| `philia-plugin`   | 插件系统（`PluginBuilder`、`Plugin` 特征、命令/中间件/事件/定时任务/会话钩子）                      |
| `philia-project`  | `config.yml` 解析校验、日志环形缓冲、通知管理与 `PhiliaRpcHost` 运行时宿主                          |

## CLI 命令参考

| 命令                                                   | 说明                                                                                 |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------ |
| `philia-rs check <config.yml> [--kind impl\|app]`      | 校验项目 `config.yml` 配置合法性（未指定 `--kind` 时自动按父目录 `Impl`/`App` 推断） |
| `philia-rs list [root]`                                | 扫描工作区（默认当前目录或 `./Project`）下已创建的 `Impl` 与 `App` 项目列表          |
| `philia-rs run [dir] [--dry-run]`                      | 在前台运行指定项目目录（默认 `.`）；加 `--dry-run` 可校验配置并执行启停自检          |
| `philia-rs tty [--dir Project/TTY] [--once <message>]` | 启动交互式终端调试实现端；指定 `--once` 时发送单条测试消息后退出                     |
| `philia-rs --help`                                     | 查看完整命令行参数说明                                                               |
