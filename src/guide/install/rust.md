---
title: Rust 实现 (philia-rs)
icon: lightbulb
order: 3
category:
  - 使用指南
---

`TRSSo/philia-rs` 是 Philia 标准与运行时的官方 Rust 实现（Rust Edition 2024），与 TypeScript 实现（`TRSSo/Philia`）保持二进制帧格式、RPC 握手协商及 `config.yml` 项目配置兼容，可混合部署或独立运行。

::: tip

- 编写自定义 Rust 应用端插件请使用官方模板 [`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template)，详见 [安装插件](./plugin.md#rust-插件模板-philia-rs-app-template) 与 [Rust 应用与插件开发](../../dev/app/rust.md)。
- 将 Rust 二进制放入 `plugin/` 并与 TypeScript 项目共用 `node . tui` 管理，请参阅 [Rust 项目与 TUI 协同管理](../manager/rust-tui.md) 与 [跨语言互通与兼容性](../../dev/interop.md)。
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

编译完成后，可执行文件位于 `target/release/philia-rs`（Windows 为 `target/release/philia-rs.exe`）。开发与校验命令如下：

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
| `philia-util`     | 公共错误类型、YAML 配置存储（`ConfigStore`）、分类日志、ULID、`ModeMatch` 及字节/URI 辅助工具       |
| `philia-connect`  | Socket（UDS / TCP / 4GB 分片）、WebSocket、HTTP（`202` 异步轮询）双向 RPC 通信层                    |
| `philia-protocol` | 通用应用协议结构体、API 客户端/分发器（`RpcApiClient` / `dispatch_api_call`）、事件路由与 `TtyImpl` |
| `philia-onebot`   | OneBot v11 实现端适配器、应用端桥接服务与单遍安全 CQ 码编解码器                                     |
| `philia-milky`    | Milky 1.3 HTTP API + `/event` WebSocket 客户端及双向协议转换器                                      |
| `philia-oicq`     | OICQ / ICQQ 兼容层客户端、联系人/群文件系统（`Gfs`）、消息段与多级事件冒泡                          |
| `philia-plugin`   | 插件系统（`PluginBuilder`、`Plugin` 特征、命令/中间件/事件/周期任务/会话钩子）                      |
| `philia-project`  | `config.yml` 解析校验、日志环形缓冲、通知管理与 `PhiliaRpcHost` 运行时宿主                          |

## CLI 命令与环境变量参考

::: info 二进制文件名说明
Cargo 编译产物与 GitHub Release 的可执行文件名均为 **`philia-rs`**（执行 `philia-rs --help` 时，Clap 帮助文本中的 Usage 命令标识显示为 `philia`；若手动将其重命名或软链接为 `philia` 亦可等效调用）。
:::

| 命令                                                   | 说明                                                                                                  |
| ------------------------------------------------------ | ----------------------------------------------------------------------------------------------------- |
| `philia-rs check <config.yml> [--kind impl\|app]`      | 校验项目 `config.yml` 配置合法性（未指定 `--kind` 时自动按父目录 `Impl`/`App` 推断）                  |
| `philia-rs list [root]`                                | 扫描工作区（默认当前目录或 `./Project`）下已创建的 `Impl` 与 `App` 项目列表                           |
| `philia-rs run [dir] [--dry-run]`                      | 在前台运行内置的 `Milky`（实现端）或 `OneBotv11`（实现端/应用端）项目；`--dry-run` 执行启停自检后退出 |
| `philia-rs tty [--dir Project/TTY] [--once <message>]` | 启动交互式终端调试实现端（输入 `exit` 或 `quit` 退出）；指定 `--once` 时发送单条测试消息后立即退出    |
| `philia-rs --help`                                     | 查看完整命令行参数说明                                                                                |

- **日志环境变量（`RUST_LOG`）**：基于 `philia-util::init_tracing_subscriber` 或 `philia-rs-app-template` 构建的二进制支持通过 `RUST_LOG` 环境变量过滤终端日志（如 `RUST_LOG=debug` 或 `RUST_LOG=philia=trace`，`philia-rs-app-template` 默认级别为 `info`）。
- **运行自定义 Rust 插件应用**：`philia-rs run` 针对内置标准协议桥接项目（`Milky`、`OneBotv11`）；使用 `philia-plugin` 编写的 Rust 应用端工程（如 `philia-rs-app-template`）会编译为独立二进制并通过 `<二进制名> run Project/App/<项目名>` 启动。
