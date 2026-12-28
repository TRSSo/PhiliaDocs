---
title: Rust 插件开发
icon: code
order: 3
category:
  - 开发指南
  - 应用协议
  - 应用端插件
---

使用 [`TRSSo/philia-rs`](https://github.com/TRSSo/philia-rs) 与官方模板 [`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template) 可以在 Rust（Edition 2024）中编写强类型插件应用、自定义 RPC 客户端或全新的协议实现端。

## 使用官方模板快速开始（`philia-rs-app-template`）

[`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template) 与 TypeScript 版 [`TRSSo/Philia-App-Template`](https://github.com/TRSSo/Philia-App-Template) 保持 `config.yml` 配置格式与内置示例插件语义一一对齐，同时支持作为**独立 CLI 程序运行**或作为 **Rust 库（Library Crate）嵌入**。

```sh
git clone https://github.com/TRSSo/philia-rs-app-template
cd philia-rs-app-template
cargo build -r

# 查看内置注册插件列表
cargo run -r -- plugins

# 生成默认 config.yml、校验配置并启动（支持 --dry-run 启停自检与 RUST_LOG 日志过滤）
cargo run -r -- init Project/App/Template --rpc-type websocket --role client --target ws://127.0.0.1:9400
cargo run -r -- check Project/App/Template/config.yml
RUST_LOG=info cargo run -r -- run Project/App/Template
```

模板 CLI 子命令与参数说明：

| 命令                                                                                                                                                                                          | 说明                                                                                                                                                     |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `philia-rs-app-template [-c <config>] init [dir] [--name <名>] [--rpc-type socket\|websocket\|http] [--role client\|server] [--target <地址>] [--prefix <前缀>] [--split <分隔符>] [--force]` | 在指定目录生成带新 ULID 的 `config.yml`（`client` 支持英文逗号分隔多个目标地址）                                                                         |
| `philia-rs-app-template [-c <config>] check [file\|dir]`                                                                                                                                      | 校验 `config.yml` 字段与通信地址格式合法性（全局 `-c/--config` 或环境变量 `PHILIA_CONFIG` 可显式覆盖配置路径）                                           |
| `philia-rs-app-template [-c <config>] run [dir\|file] [--dry-run]`                                                                                                                            | 启动双向 RPC 插件应用（支持断线后台自动重连与重订阅；独立运行时自动暴露 `<dir>/Manager` 管理套接字，托管模式下自动让出）；`--dry-run` 自检后立即优雅停止 |
| `philia-rs-app-template plugins`                                                                                                                                                              | 按优先级升序打印当前已注册的所有内置插件                                                                                                                 |

模板仓库结构与内置模块如下：

```text
philia-rs-app-template
├── src/
│   ├── lib.rs                 # 库导出入口（AppProjectConfig、Project、register_plugins、resolve_rpc_path）
│   ├── main.rs                # 独立 CLI 入口（run / check / init / plugins，读取 PHILIA_LOG / RUST_LOG 与 PHILIA_CONFIG）
│   ├── app.rs                 # 应用端项目配置与双向 RPC 运行时（支持 Socket / WebSocket 的 Client 与 Server 角色，及 Http 单向 Client）
│   └── app/                   # 内置示例插件模块（与 TypeScript 模板一一对应）
│       ├── middleware.rs      # 消息中间件：高优先级（-100）空消息过滤、耗时统计与短路拦截
│       ├── repeater.rs        # 复读机：单次 hook_wait（60s 超时）与持续 hook_set 会话钩子
│       ├── command.rs         # 命令示例：command_exact、command_multi、command_regex 与群聊限定命令
│       ├── greeting.rs        # 结构体插件示例：实现 philia_plugin::Plugin 特征（对应 TS 类插件）
│       └── event_notice.rs    # 事件与生命周期：群通知、请求事件、周期任务与启停/连接回调
└── tests/
    └── template_tests.rs      # 单元测试及 WebSocket Client / TCP Socket Server 端到端集成测试
```

::: tip 与 TypeScript 宿主工作区及 TUI 混布

- 直接将 Rust 插件工程放入工作区的 `plugin/<名称>` 或 `plugins/<名称>` 目录（或通过 `node . tui` → `📦 插件管理` / `philia-rs plugin new` 一键初始化），即可在 `node . tui` 与 `philia-rs tui` 中统一创建、编译、启停及采集日志，详见 [Rust 项目与 TUI 协同管理](../../guide/manager/rust-tui.md) 与 [跨语言互通与兼容性](../interop.md)。
- 如需参考包含外部服务自动安装托管、进程监督与多协议转换的完整 Rust 生产级应用插件实现，可参阅官方仓库 [`TRSSo/philia-rs-app-gscore`](https://github.com/TRSSo/philia-rs-app-gscore)。
  :::

## 依赖引入

在自有项目的 `Cargo.toml` 中，推荐按需引入精简子 crate（避免编译无关的第三方协议适配器），也可直接引入顶层聚合包 `philia-rs`：

```toml
[dependencies]
philia-util = { git = "https://github.com/TRSSo/philia-rs.git" }
philia-connect = { git = "https://github.com/TRSSo/philia-rs.git" }
philia-protocol = { git = "https://github.com/TRSSo/philia-rs.git" }
philia-plugin = { git = "https://github.com/TRSSo/philia-rs.git" }
philia-project = { git = "https://github.com/TRSSo/philia-rs.git" }
tokio = { version = "1", features = ["full"] }
```

::: tip
代码格式遵循 `TRSSo/philia-rs` 统一规范，在仓库根目录放置 `rustfmt.toml`（设置 `tab_spaces = 2`）。
:::

## 编写插件：`PluginBuilder` 与 `Plugin` 特征

`philia-plugin` 提供了与 TypeScript 插件系统语义一致的函数式构建器 `PluginBuilder` 以及面向结构体的 `Plugin` 特征，完整支持精确命令（`command_exact`）、多别名命令（`command_multi`）、正则命令（`command_regex`）、优先级中间件（`middleware` 继承插件优先级，`use_middleware` 可单独指定中间件优先级）、事件监听（`on_event`）、周期任务（`schedule_interval`，首次触发在首个周期结束后执行）以及会话钩子（`hook_set` / `hook_once` / `hook_wait`，钩子返回 `Ok(true)` 表示拦截，返回 `Ok(false)` 表示继续向后派发）。

### 1. 函数式构建器（`PluginBuilder`）

```rust
use std::sync::Arc;
use std::time::Duration;
use philia_plugin::{HookCancelHandle, PluginBuilder, PluginDef, extract_text_message};
use philia_protocol::MessageSegment;
use regex::Regex;
use tokio::sync::Mutex;

pub fn repeater_plugin() -> PluginDef {
  let repeat_re = Regex::new(r"^复读(?:\s+([\s\S]*))?$").expect("valid repeat regex");
  let mode_re = Regex::new(r"^复读模式$").expect("valid repeat mode regex");

  PluginBuilder::new("复读机", "发送 /复读 [内容] 单次复读，或发送 /复读模式 进入持续复读。")
    .command_regex(repeat_re, None, |ctx, caps| async move {
      let inline = caps.get(1).and_then(|v| v.as_deref()).map(str::trim).unwrap_or("");
      if !inline.is_empty() {
        ctx.reply(vec![MessageSegment::text(inline)]).await?;
        return Ok(());
      }

      ctx.reply(vec![MessageSegment::text("请发送要复读的内容，发送“取消”可结束。")]).await?;
      if let Ok(next_ctx) = ctx.hook_wait(None, Some(Duration::from_secs(60))).await {
        let text = extract_text_message(&next_ctx.event);
        let trimmed = text.trim();
        let reply = if trimmed == "取消" { "已取消复读。" } else { trimmed };
        next_ctx.reply(vec![MessageSegment::text(reply)]).await?;
      }
      Ok(())
    })
    .command_regex(mode_re, None, |ctx, _caps| async move {
      ctx.reply(vec![MessageSegment::text("已进入复读模式，发送“退出”或“取消”结束。")]).await?;
      let slot: Arc<Mutex<Option<HookCancelHandle>>> = Arc::new(Mutex::new(None));
      let slot_ref = Arc::clone(&slot);
      let handle = ctx
        .hook_set(
          Arc::new(move |next_ctx| {
            let slot_ref = Arc::clone(&slot_ref);
            Box::pin(async move {
              let text = extract_text_message(&next_ctx.event);
              let trimmed = text.trim();
              if trimmed == "退出" || trimmed == "取消" {
                if let Some(h) = slot_ref.lock().await.take() {
                  h.cancel().await;
                }
                next_ctx.reply(vec![MessageSegment::text("已退出复读模式。")]).await?;
                return Ok(true);
              }
              next_ctx.reply(vec![MessageSegment::text(trimmed)]).await?;
              Ok(true)
            })
          }),
          None,
        )
        .await;
      *slot.lock().await = Some(handle);
      Ok(())
    })
    .build()
}
```

### 2. 结构体特征（`impl Plugin`）

```rust
use philia_plugin::{Plugin, PluginBuilder};
use philia_protocol::MessageSegment;
use regex::Regex;

#[derive(Debug, Default, Clone, Copy)]
pub struct GreetingPlugin;

impl Plugin for GreetingPlugin {
  fn name(&self) -> &str {
    "群问候"
  }

  fn desc(&self) -> &str {
    "在群聊中发送 /你好 [昵称] 获得问候。"
  }

  fn configure(&self, builder: PluginBuilder) -> PluginBuilder {
    let greet_re = Regex::new(r"^你好(?:\s+(.*))?$").expect("valid greeting regex");
    builder.command_regex(greet_re, Some("group"), |ctx, caps| async move {
      let default_name = ctx
        .event
        .member
        .as_ref()
        .map(|m| m.card.trim())
        .filter(|c| !c.is_empty())
        .or_else(|| {
          ctx
            .event
            .user
            .extra
            .get("card")
            .and_then(|v| v.as_str())
            .map(str::trim)
            .filter(|c| !c.is_empty())
        })
        .unwrap_or(ctx.event.user.name.as_str());
      let target = caps
        .get(1)
        .and_then(|v| v.as_deref())
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .unwrap_or(default_name);
      let group_name = ctx.event.group.as_ref().map(|g| g.name.as_str()).unwrap_or("本群");
      ctx
        .reply(vec![MessageSegment::text(format!("你好，{target}！欢迎在 {group_name} 交流。"))])
        .await?;
      Ok(())
    })
  }
}
```

### 3. 作为库嵌入并托管双向 RPC 项目

可将 `philia-rs-app-template` 作为依赖引入，通过 `Project::with_custom_plugins` 注册自定义插件并交由 `ProjectManager` 统一管理启停、日志与通知：

```rust
use std::sync::Arc;
use philia_project::{ManagedProject, ProjectManager};
use philia_rs_app_template::{AppProjectConfig, Project, register_plugins};

pub async fn run_custom_app() -> philia_util::Result<()> {
  let cfg = AppProjectConfig::load_from_file("config.yml".as_ref())?;
  let mgr_cfg = cfg.manager.clone().unwrap_or_default();
  let project = Arc::new(Project::with_custom_plugins(cfg, ".", |manager| {
    register_plugins(manager);
    // manager.register(my_custom_plugin());
  })?);
  let manager = ProjectManager::new(project as Arc<dyn ManagedProject>, mgr_cfg)?;
  manager.start().await?;
  let _ = tokio::signal::ctrl_c().await;
  manager.stop().await
}
```

## 直接通过底层 RPC 调用与暴露协议服务

- **作为应用端调用实现端 API**：通过 `philia_connect` 建立 `SocketClient`、`WsClient` 或 `HttpRpcClient`（需要断线自动重连时可调用 `SocketClient::connect_with_reconnect` / `WsClient::connect_with_reconnect`），包装为 `philia_protocol::RpcApiClient` 后即可直接调用 `PhiliaApi` 特征上的全部强类型异步方法（如 `get_version()`、`get_self_info(false)`、`send_msg("group", gid, segments)`）。
- **作为实现端暴露 `PhiliaApi`**：实现 `PhiliaApi` 特征后，配合 `EventRouter` 与 `philia_project::PhiliaRpcHost::new(rpc_config, api, router)`（或 `build_api_handle_map`），即可一键托管支持 `receiveEvent` / `unreceiveEvent` 的 Socket、WebSocket 及可选 HTTP RPC 服务。

## 上下文持久化存储、权限分级与单测底座（`TestHost`）

- **子插件数据目录与原子 KV（`ctx.data_dir` / `ctx.kv`）**：每个子插件在运行期自动分配独立的 `<project_dir>/data/plugins/<插件标识>` 目录与原子 JSON `KvStore`（`get` / `set` / `delete`），同时支持在 `<project_dir>/data/plugins.yml` 中持久化 `enabled`、`enable_groups`、`disable_groups` 与子插件专属 `config`（通过 `ctx.config_as::<T>()` 反序列化）。
- **命令权限分级强校验（`PermissionLevel`）**：通过 `PluginBuilder::command_with_permission`（或 `CommandDef.permission`）声明 `Owner`、`Admin`、`User`、`Ban` 等级后，`EventDispatcher` 会在命令触发前自动校验调用者身份与群管理员角色。
- **零套接字单测底座（`philia_plugin::testing::TestHost`）**：在单元测试中使用 `TestHost::new(vec![my_plugin()])` 即可直接调用 `send_message`、`send_notice`、`wait_for_hook` 并断言 `sent_messages()`，无需启动真实 Socket 服务。

## 插件清单与二进制查找规范（托管集成）

当 `TRSSo/Philia`（`node . tui` / `Philia-WebUI`）或 `philia-rs` 扫描 `plugin/` 与 `plugins/` 目录托管运行 Rust 二进制插件时，遵循以下查找与环境变量约定：

1. **清单配置来源（优先级从高到低）**：
   - 插件根目录下的 `philia.yml` / `philia.yaml` / `philia.json`（推荐在首行添加 `# yaml-language-server: $schema=https://p.trss.me/schema/philia-manifest.schema.json`）
   - `Cargo.toml` 中的 `[package]`、`[[bin]]` 与 `[package.metadata.philia]`
2. **`[package.metadata.philia]` 支持字段**：
   ```toml
   [package.metadata.philia]
   runtime = "rust"
   role = "app"               # "app"（默认）| "impl" | "both"
   profile = "release"        # "release"（默认）| "debug"
   # bin = "bin/custom-bin"   # 可选：显式指定可执行文件相对路径
   # args = ["run"]           # 可选：启动参数模板（支持 {dir} 与 {config} 占位符）
   # build = "cargo build -r" # 可选：自定义构建命令
   description = "自定义 Rust 插件描述"
   ```
3. **可执行文件搜索顺序**（Windows 自动补齐 `.exe` / `.cmd` / `.bat`）：
   - 清单显式指定的 `bin` 路径
   - `$CARGO_TARGET_DIR/<profile>/<bin_name>` 与 `target/<release|debug>/<bin_name>`（自动兼容 `-` 与 `_` 变体）
   - `bin/<bin_name>` 或插件根目录下的预编译二进制文件
4. **托管子进程注入环境变量**：
   - `PHILIA_PROJECT_DIR`：项目实例目录绝对路径（子进程工作目录）
   - `PHILIA_CONFIG` / `PHILIA_CONFIG_PATH`：实例 `config.yml` 绝对路径
   - `PHILIA_PLUGIN_DIR`：插件目录绝对路径
   - `PHILIA_MANAGER_HOSTED=1` / `PHILIA_MANAGED=1`：指示由外层宿主绑定 `<项目目录>/Manager` 套接字并采集分级日志

## `philia-rs` 工作区模块划分与源码校验

| Crate             | 职责说明                                                                                              |
| ----------------- | ----------------------------------------------------------------------------------------------------- |
| `philia-rs`       | 顶层聚合库、命令行入口与无 Node 原生 `axum` WebUI 核心运维回退服务                                    |
| `philia-util`     | 公共错误类型、YAML 配置存储（`ConfigStore`）、分类日志、ULID、`ModeMatch` 与 URI 工具                 |
| `philia-connect`  | Socket（UDS / TCP / 4GB 分片）、WebSocket、HTTP（`202` 异步轮询与 `/events` SSE 推送）双向鉴权 RPC 层 |
| `philia-protocol` | 应用协议结构体（含递归 `Forward` 消息段）、`RpcApiClient`、256 条 `seq` 事件回放缓冲与 `TtyImpl`      |
| `philia-onebot`   | OneBot v11 实现端适配器、应用端桥接服务与单遍安全 CQ 码编解码器                                       |
| `philia-milky`    | Milky 1.3 HTTP API + `/event` WebSocket 客户端及双向协议转换器                                        |
| `philia-oicq`     | OICQ / ICQQ 兼容层客户端、联系人/群文件系统（`Gfs`）、消息段与多级事件冒泡                            |
| `philia-plugin`   | 插件构建器、权限与分群黑白名单分发、持久化 `KvStore` 及 `testing::TestHost`                           |
| `philia-project`  | `config.yml` / `philia.yml` Schema 解析校验、日志环形缓冲、Notice v2 与 `PhiliaRpcHost`               |

源码开发与打包门禁命令：

```sh
cargo fmt --all --check
cargo clippy -r --workspace --all-targets -- -D warnings
cargo test -r --workspace
cargo package --workspace --no-verify
```
