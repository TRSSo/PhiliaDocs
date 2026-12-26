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

可前往 [GitHub Releases](https://github.com/TRSSo/philia-rs/releases) 直接下载对应平台构建产物（`philia-rs-windows-x64.exe`、`philia-rs-macos-arm64`、`philia-rs-linux-x64`、`philia-rs-linux-arm64`），并使用附带的 `sha512sums.txt` 校验文件完整性：

```sh
sha512sum -c sha512sums.txt --ignore-missing
```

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

| 命令                                                            | 说明                                                                                                                      |
| --------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `philia-rs tui [--root <dir>]`                                  | 启动交互式 TUI 项目与插件管理器（支持创建/启停/日志查看及 Rust 插件工程管理）                                             |
| `philia-rs run [dir] [--dry-run] [--root <dir>]`                | 在前台运行内置协议（`Milky` / `OneBotv11`）或工作区插件项目，并自动绑定 `<dir>/Manager` 管理套接字                        |
| `philia-rs start [dir] [--root <dir>]`                          | 以独立后台守护进程启动项目，并等待 `<dir>/Manager` Socket RPC 就绪                                                        |
| `philia-rs stop [dir]`                                          | 通过 `<dir>/Manager` Socket RPC 通知运行中的后台项目优雅停止                                                              |
| `philia-rs plugin <list\|new\|build\|remove>`                   | 扫描、脚手架新建（`--role app\|impl`）、编译（支持 `<name\|all> [--debug]`）或移除 `plugin/` 与 `plugins/` 下的工作区插件 |
| `philia-rs list [root]`                                         | 扫描列出工作区下已创建的 `Project/{Impl,App}/*` 实例及已发现的 Rust / TypeScript 插件                                     |
| `philia-rs check <file\|dir> [--kind impl\|app] [--root <dir>]` | 校验项目 `config.yml` 配置合法性（未指定 `--kind` 时自动按父目录 `Impl`/`App` 或已发现插件角色推断）                      |
| `philia-rs tty [--dir Project/TTY] [--once <message>]`          | 启动交互式终端调试实现端（输入 `exit` 或 `quit` 退出）；指定 `--once` 时发送单条测试消息后立即退出                        |
| `philia-rs service systemd [--root <dir>] [--dir <project>] [--name <unit>] [--out <path>] [--write [path]]` | 生成（或直接写入）Linux `systemd` 守护服务单元文件（默认指向 `<root>/Project/Impl/Default`） |
| `philia-rs --help`                                              | 查看完整命令行参数说明                                                                                                    |

- **日志环境变量（`PHILIA_LOG` / `RUST_LOG`）**：`philia-rs` 与 `philia-rs-app-template` 优先读取 `PHILIA_LOG`，未设置时读取 `RUST_LOG`（默认级别为 `info`，例如 `PHILIA_LOG=debug` 或 `RUST_LOG=philia=trace`）。
- **运行工作区 Rust 插件**：既可通过 `philia-rs tui`、`philia-rs run Project/App/<项目名>`、`philia-rs start Project/App/<项目名>` 或 `node . tui` 托管运行 `plugin/` 与 `plugins/` 下的插件实例，也可直接调用编译后的独立插件二进制 `<二进制名> run Project/App/<项目名>`。
