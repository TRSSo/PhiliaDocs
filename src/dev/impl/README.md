---
dir: { order: 7 }
title: 实现端
icon: code
order: 1
category:
  - 开发指南
  - 应用协议
  - 实现端
---

实现端是应用端与聊天平台沟通的桥梁。通过实现端将各平台的私有协议统一转换为 Philia [通信协议](../comm/)与[应用协议](../proto/)，应用端无需修改业务代码即可接入多种聊天平台。

官方在 TypeScript（`TRSSo/Philia`）与 Rust（`TRSSo/philia-rs`）中内置了以下实现端适配器，同时提供独立插件 [`TRSSo/Philia-Impl-ICQQ`](./icqq.md)：

<Catalog />
