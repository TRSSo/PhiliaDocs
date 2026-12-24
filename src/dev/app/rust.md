---
title: Rust 应用与插件开发
icon: code
order: 4
category:
  - 开发指南
  - 应用协议
  - 应用端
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

# 生成默认 config.yml、校验配置并启动（支持 --dry-run 启停自检）
cargo run -r -- init Project/App/Template --rpc-type websocket --role client --target ws://127.0.0.1:9400
cargo run -r -- check Project/App/Template/config.yml
cargo run -r -- run Project/App/Template
```

模板仓库结构与内置模块如下：

```text
philia-rs-app-template
├── src/
│   ├── lib.rs                 # 库导出入口（AppProjectConfig、Project、register_plugins 等）
│   ├── main.rs                # 独立 CLI 入口（run / check / init / plugins）
│   ├── app.rs                 # 应用端项目配置与双向 RPC 运行时（支持 Socket / WebSocket 的 Client 与 Server 角色）
│   └── app/                   # 内置示例插件模块（与 TypeScript 模板一一对应）
│       ├── middleware.rs      # 消息中间件：高优先级空消息过滤、耗时统计与短路拦截
│       ├── repeater.rs        # 复读机：单次 hook_wait 与持续 hook_set 会话钩子
│       ├── command.rs         # 命令示例：command_exact、command_multi、command_regex 与群聊限定命令
│       ├── greeting.rs        # 结构体插件示例：实现 philia_plugin::Plugin 特征（对应 TS 类插件）
│       └── event_notice.rs    # 事件与生命周期：群通知、请求事件、周期任务与启停/连接回调
└── tests/
    └── template_tests.rs      # 单元测试及 WebSocket Client / TCP Socket Server 端到端集成测试
```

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

`philia-plugin` 提供了与 TypeScript 插件系统语义一致的函数式构建器 `PluginBuilder` 以及面向结构体的 `Plugin` 特征，完整支持精确命令、多别名命令、正则命令、优先级中间件、事件监听、周期任务（`schedule_interval`）以及会话钩子（`hook_set` / `hook_once` / `hook_wait`）。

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
      let target = caps
        .get(1)
        .and_then(|v| v.as_deref())
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .unwrap_or(ctx.event.user.name.as_str());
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

- **作为应用端调用实现端 API**：通过 `philia_connect` 建立 `SocketClient`、`WsClient` 或 `HttpRpcClient`，包装为 `philia_protocol::RpcApiClient` 后即可直接调用 `PhiliaApi` 特征上的全部强类型异步方法（如 `get_version()`、`get_self_info(false)`、`send_msg("group", gid, segments)`）。
- **作为实现端暴露 `PhiliaApi`**：实现 `PhiliaApi` 特征后，配合 `EventRouter` 与 `philia_project::PhiliaRpcHost::new(rpc_config, api, router)`（或 `build_api_handle_map`），即可一键托管支持 `receiveEvent` / `unreceiveEvent` 的 Socket、WebSocket 及可选 HTTP RPC 服务。
