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

应用端作为实际业务功能与下游协议桥接的承载端，通过[通信协议](../comm/)连接实现端，并调用标准的[应用协议](../proto/)收发事件与执行操作。

- **编写业务功能插件**：请前往 **[应用端插件](../plugin/)** 章节查看 [TypeScript 插件开发](../plugin/ts.md) 与 [Rust 插件开发](../plugin/rust.md)。
- **内置协议桥接与兼容层**：
  - **[OneBot v11 应用端桥接](./onebot-v11.md)**：将任意 Philia 实现端反向暴露为标准 OneBot v11 接口，无缝兼容现有 OneBot 生态框架。
  - **[OICQ / ICQQ 兼容层](./oicq.md)**：为基于 `oicq` / `icqq` API 习惯编写的应用（如 Yunzai 系列插件）提供平滑迁移封装。

遇到开发问题，需要技术支持，可加群：[开发者(833565573)](https://qm.qq.com/q/oFJR8VVECA)

<Catalog />
