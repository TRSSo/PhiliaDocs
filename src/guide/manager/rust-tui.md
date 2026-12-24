---
title: Rust 项目与 TUI 协同管理
icon: lightbulb
order: 5
category:
  - 使用指南
---

`TRSSo/Philia`（`node . tui`）与 `TRSSo/philia-rs`（`philia-rs tui`）均原生支持在同一工作区下扫描、创建、编译、配置并守护运行 TypeScript 插件与 Rust 二进制插件（如 [`philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template) 或 `philia-rs plugin new` 生成的插件工程），无需手写任何 JS 包装脚本。

## 双端目录约定与原生能力矩阵

1. **双插件目录自动扫描（`plugin/` 与 `plugins/`）**：
   - `node . tui`、`node . run` 与 `philia-rs` 均会同时扫描工作区根目录下的 **`plugin/`** 与 **`plugins/`**。
   - 当插件目录中存在 `Cargo.toml`（或 `philia.yml` 声明 `runtime: rust` / 指定 `bin` 可执行文件）时，管理器会自动将其识别为 **Rust 二进制插件**（即使目录内同时附带可选的 `lib/app.js` 桥接文件，`Cargo.toml` 也具有更高优先级，不会被误判为未编译的 TS 插件）。
2. **`Project/` 实例目录与 `Manager` 套接字完全互通**：
   - 两端均扫描 `Project/Impl/<实例名>` 与 `Project/App/<实例名>`，同时识别 `config.yml` 中的 `plugin: <插件名>`（优先）与 `name: <插件名>` 字段。
   - 运行期管理套接字（`<项目实例目录>/Manager`）在 Linux（`\0` 抽象命名空间 UDS）、Windows（`\\?\pipe\` 命名管道）和 macOS（文件系统 UDS，自动清理残留 `S_IFSOCK`）上保持一致的线协议，完整支持后台启停、实时追踪日志（`getLog` / `followLog`）与通知交互。
   - 当 `node . tui` 或 `philia-rs tui` 以托管子进程方式启动 Rust 插件时，会自动注入环境变量 `PHILIA_MANAGER_HOSTED=1`（及兼容变量 `PHILIA_MANAGED=1`）与 `PHILIA_CONFIG=<实例config.yml路径>`，由宿主进程统一绑定 `<项目实例目录>/Manager` 并将子进程 `tracing` 输出（自动去除 ANSI 颜色转义并按 `TRACE`/`DEBUG`/`INFO`/`WARN`/`ERROR` 分级）汇入管理器日志与 `Log/*.zst` 归档。

| 操作能力                                  | `node . tui` / `node . run` (TS)                            | `philia-rs` CLI / `philia-rs tui`                      | Rust 插件二进制 (`philia-rs-app-template`)     |
| ----------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------------ | ---------------------------------------------- |
| 扫描 `plugin/`、`plugins/` 与 `Project/*` | 原生支持（TS + Rust Cargo / 预编译二进制）                  | 原生支持（`philia-rs list` / `philia-rs plugin list`） | —                                              |
| 脚手架新建或从镜像源克隆 Rust / TS 插件   | 支持（TUI `📦 插件管理`，内置 GitHub/Gitee/GitLab/GitCode） | 支持（`philia-rs plugin new` 及 `philia-rs tui`）      | —                                              |
| 编译与自检插件工程                        | 支持（自动调用 `cargo build` / `pnpm run build`）           | 支持（`philia-rs plugin build <name\|all> [--debug]`） | 支持（`<bin> check` / `<bin> plugins`）        |
| 交互式创建与编辑实例 `config.yml`         | 支持（创建项目 + 实例菜单 `⚙️ 设置`）                       | 支持（`philia-rs tui` 创建项目与校验）                 | 支持（`<bin> init Project/App/<名> ...`）      |
| 后台守护启动 / 停止 / 实时日志            | 原生支持（`RustBinaryProject` 子进程托管）                  | 原生支持（`philia-rs start` / `stop` / `tui`）         | 独立运行时自动暴露 `<实例目录>/Manager` 套接字 |

## 方式一：通过 `node . tui` 一站式管理 Rust 插件（推荐）

在 `Philia` 根目录下启动交互式管理器：

```sh
node . tui
```

### 1. 安装、新建与编译 Rust 插件（`📦 插件管理`）

在主菜单选择 **`📦 插件管理`**，可直接完成以下全生命周期操作：

- **从官方模板仓库克隆**：选择 `克隆官方 Rust 应用插件模板 (philia-rs-app-template)`，按网络环境选择 `GitHub`、`Gitee`、`GitLab` 或 `GitCode` 镜像源，克隆至 `plugin/<名称>` 或 `plugins/<名称>` 后可一键执行 `cargo build --release`。
- **本地初始化 Rust 插件脚手架**：选择 `新建本地 Rust 二进制插件脚手架 (Cargo.toml + src/main.rs)`，自动生成兼容 `philia-rs`（含 `PluginAppHost`、`run` / `check` / `plugins` 子命令、`-c/--config`、`PHILIA_CONFIG` 及 Unix `SIGINT`/`SIGTERM` 优雅退出）的完整 Rust 工程。
- **配置插件清单（`philia.yml`）**：可视化配置插件角色（`app` / `impl` / `both`）、Cargo 编译配置（`release` / `debug`）、自定义二进制路径（`bin`）、启动参数模板（`args`，支持 `{dir}` 与 `{config}` 占位符，默认 `["run"]`）及自定义构建命令（`build`）。
- **源码编辑、可用性校验与删除**：支持直接调用 `$VISUAL` / `$EDITOR`（Windows 默认 `notepad`，类 Unix 默认 `vi`，亦支持 `code --wait` 等带参数命令）打开 `src/main.rs` 或 `Cargo.toml`，以及一键执行 `--version` / `cargo check` 自检。

### 2. 创建实例、修改设置与启停运行

1. 返回主菜单选择 **`创建项目 → 应用端（或实现端）`**，列表中会直接显示已发现的 `[Rust]` 插件（若尚未编译，首次启动实例时也会自动触发 `cargo build`）。
2. 按向导填写命令前缀（默认 `/`）、分隔符（默认空格）与 `philia` 通信配置（Linux、Windows、macOS 本地均支持直接选择已有 `Socket` `Server` 项目，或使用 `tcp://` / `WebSocket`）。
3. 在主菜单选中已创建的实例即可执行 **启动（后台守护）**、**前台**、**停止**、**重启**、**日志（实时追踪与历史归档查看）**，或进入 **`⚙️ 设置`** 修改命令前缀、RPC 连接地址、日志等级与校验 `config.yml`。

## 方式二：通过 `philia-rs` CLI 与 TUI 原生管理

在纯 Rust 部署环境（无需安装 Node.js）下，可直接使用 `philia-rs` 二进制管理整个工作区：

```sh
# 1. 在 plugin/my-bot 下初始化一个新的 Rust 应用插件并编译
philia-rs plugin new my-bot --role app
philia-rs plugin build my-bot

# 2. 查看工作区已发现的插件与项目实例
philia-rs plugin list
philia-rs list

# 3. 打开 Rust 交互式 TUI 创建实例，或通过命令行后台启停
philia-rs tui
philia-rs check Project/App/MyBot/config.yml
philia-rs start Project/App/MyBot
philia-rs stop Project/App/MyBot
```

## 插件清单与二进制查找规范

管理器按以下顺序自动解析 Rust 插件元数据与可执行文件（跨平台自动补齐 Windows `.exe` / `.cmd` / `.bat` 后缀）：

1. **清单配置来源（优先级从高到低）**：
   - 插件根目录下的 `philia.yml` / `philia.yaml` / `philia.json`（或 `package.json` 中的 `"philia"` 字段）
   - `Cargo.toml` 中的 `[package]`（`name`、`description`、`default-run`）、`[[bin]]` 与 `[package.metadata.philia]`
2. **`[package.metadata.philia]` / `philia.yml` 支持字段**：

```toml
[package.metadata.philia]
runtime = "rust"
role = "app"              # 可选 "app"（默认）| "impl" | "both"（兼容别名 type / kind）
profile = "release"       # 可选 "release"（默认）| "debug"
# bin = "bin/custom-bin"  # 可选：显式指定可执行文件相对路径
# args = ["run"]          # 可选：自定义启动参数（支持 {dir} 与 {config} 占位符，默认 ["run"]）
# build = "cargo build -r"# 可选：自定义构建命令
description = "自定义 Rust 插件描述"
```

3. **可执行文件搜索顺序**：
   - 清单显式指定的 `bin` 路径
   - `$CARGO_TARGET_DIR/<profile>/<bin_name>` 与 `target/<release|debug>/<bin_name>`（自动匹配连字符 `-` 与下划线 `_` 命名变体）
   - `bin/<bin_name>`（或 `bin/` 下唯一的可执行文件）
   - 插件根目录下的同名或带平台后缀（如 `philia-rs-app-template-linux-x64`）预编译二进制文件

4. **托管子进程注入环境变量**：
   - `PHILIA_PROJECT_DIR`：项目实例目录绝对路径（子进程 `cwd` 亦为此目录）
   - `PHILIA_CONFIG` / `PHILIA_CONFIG_PATH`：实例 `config.yml` 绝对路径
   - `PHILIA_PLUGIN_DIR`：插件工程目录绝对路径
   - `PHILIA_MANAGER_HOSTED=1` / `PHILIA_MANAGED=1`：指示当前进程由外层 `Manager` 托管

::: tip 跨语言启动顺序提示
当 Rust 插件配置为 `philia.role: Client` 时，首次启动阶段会校验与对端 `Server` 的初始连接握手（连接建立后运行期若对端重启会自动重连并重新订阅事件）。因此请**先启动 `role: Server` 的一端，再启动 Rust `role: Client` 实例**。
:::
