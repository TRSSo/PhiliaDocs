---
title: Rust 应用与插件开发
icon: code
order: 4
category:
  - 开发指南
  - 应用协议
  - 应用端
---

使用 [`TRSSo/philia-rs`](https://github.com/TRSSo/philia-rs) 可以在 Rust（Edition 2024）中编写强类型插件应用、自定义 RPC 客户端或全新的协议实现端。

## 依赖引入

在你的 `Cargo.toml` 中按需引入聚合包 `philia` 或子 crate：

```toml
[dependencies]
philia = { git = "https://github.com/TRSSo/philia-rs" }
tokio = { version = "1", features = ["full"] }
```

## 使用 `PluginBuilder` 与 `PluginAppHost` 编写插件

`philia-plugin` 提供了与 TypeScript 插件系统语义一致的构建器 `PluginBuilder`（以及面向结构体的 `Plugin` trait），支持精确命令、多别名命令、正则命令、优先级中间件、事件监听、周期任务（`schedule_interval`）以及会话上下文钩子（`hook_set` / `hook_once` / `hook_wait`）：

```rust
use std::sync::Arc;
use std::time::Duration;
use philia::plugin::{CommandConfig, HookOptions, PluginAppConfig, PluginAppHost, PluginBuilder};
use philia::protocol::{MessageSegment, PhiliaApi, SelfInfo};
use philia::util::Result;

pub async fn setup_host(api: Arc<dyn PhiliaApi>, self_info: SelfInfo) -> Result<PluginAppHost> {
    let plugin = PluginBuilder::new("echo-plugin", "基础回显与交互示例")
        .priority(10)
        // 精确命令：匹配 "<prefix>echo<split><args>"（如 "/echo 你好"）
        .command_exact("echo", None, |ctx, args| async move {
            ctx.reply(vec![MessageSegment::text(format!("echo: {args}"))]).await?;
            Ok(())
        })
        // 等待同一用户在当前会话的下一条消息（带 30 秒超时）
        .command_exact("ask", None, |ctx, _args| async move {
            ctx.reply(vec![MessageSegment::text("请在 30 秒内回复确认内容：")]).await?;
            let next_ctx = ctx
                .hook_wait(None::<HookOptions>, Some(Duration::from_secs(30)))
                .await?;
            ctx.reply(vec![MessageSegment::text(format!(
                "已收到回复：{}",
                next_ctx.event.summary
            ))])
            .await?;
            Ok(())
        })
        // 请求事件自动审批示例
        .on_event("request", Some("user_add"), |ctx| async move {
            ctx.approve_request(true, None, false).await
        })
        .build();

    let config = PluginAppConfig::new(
        "app-01",
        "RustBotApp",
        CommandConfig {
            prefix: "/".to_string(),
            split: " ".to_string(),
        },
    );
    let mut host = PluginAppHost::new(config)?;
    host.manager.register(plugin);
    host.start().await;
    host.connect_client("impl-main", api, self_info).await;
    Ok(host)
}
```

## 直接通过 RPC 调用与暴露协议服务

- **作为应用端调用实现端 API**：通过 `philia_connect` 建立 `SocketClient`、`WsClient` 或 `HttpRpcClient`，包装为 `philia_protocol::RpcApiClient` 后即可直接调用 `PhiliaApi` trait 上的全部强类型异步方法（如 `get_version()`、`get_self_info(false)`、`send_msg("group", gid, segments)`）。
- **作为实现端暴露 `PhiliaApi`**：实现 `PhiliaApi` trait 后，配合 `EventRouter` 与 `philia_project::PhiliaRpcHost::new(rpc_config, api, router)`（或 `build_api_handle_map`），即可一键托管支持 `receiveEvent` / `unreceiveEvent` 的 Socket、WebSocket 及可选 HTTP RPC 服务。
