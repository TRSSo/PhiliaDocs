---
dir: { order: 8 }
title: 应用端
icon: code
order: 1
category:
  - 开发指南
  - 应用协议
  - 应用端
---

应用端作为实际业务功能的承载端，通过[通信协议](../comm/)连接实现端，并调用标准的[应用协议](../proto/)收发事件与执行操作。

官方提供了多种应用端开发模板与桥接方案：

- **[TypeScript 应用端插件系统](../plugin/)**：开箱即用的命令匹配、中间件、会话钩子与定时任务框架，配套官方模板仓库 [`TRSSo/Philia-App-Template`](https://github.com/TRSSo/Philia-App-Template)。
- **[Rust 应用端与插件开发](./rust.md)**：使用 `philia-rs` 编写强类型高性能原生应用或插件，配套官方双形态（独立 CLI + 库）模板仓库 [`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template)。
- **[OneBot v11 应用端桥接](./onebot-v11.md)**：将任意 Philia 实现端反向暴露为标准 OneBot v11 接口，无缝兼容现有 OneBot 生态框架。
- **[OICQ / ICQQ 兼容层](./oicq.md)**：为基于 `oicq` / `icqq` API 习惯编写的应用（如 Yunzai 系列插件）提供平滑迁移封装。

遇到开发问题，需要技术支持，可加群：[开发者(833565573)](https://qm.qq.com/q/oFJR8VVECA)

<Catalog />
