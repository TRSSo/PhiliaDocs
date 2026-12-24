---
title: 了解 Philia
icon: code
order: 2
category:
  - 开发指南
---

## Philia 是什么？

Philia 是一个聊天应用接口标准 + 实现端 + 应用端生态。

## Philia 协议是什么？

Philia 协议类似于 OneBot 协议，是一个通用聊天应用接口标准。

::: info
OneBot 是一个聊天机器人应用接口标准，旨在统一不同聊天平台上的机器人应用开发接口，使开发者只需编写一次业务逻辑代码即可应用到多种机器人平台。
:::

## Philia 与 OneBot 的区别？

- OneBot V11 主要针对 QQ 平台设计，Philia 面向多平台扩展设计，同时保留平台专属扩展通道。
- OneBot V12 缺乏配套实现支持，Philia 同步维护协议标准、实现端适配器与应用端开发框架。

## Philia 支持的开发语言？

Philia 协议本身与语言无关，任何实现[通信协议](./comm/)与[调用协议](./call.md)的语言均可接入。目前官方提供两套完整且线协议（wire-format）互通的实现：

- **TypeScript 实现（[TRSSo/Philia](https://github.com/TRSSo/Philia)）**：基于 Node.js 24+ ESM，包含 `connect` 通信层（Socket / TCP / WebSocket / HTTP）、交互式 TUI 项目管理器、应用端插件系统（配套模板 [`TRSSo/Philia-App-Template`](https://github.com/TRSSo/Philia-App-Template)），以及 `TTY`、`OneBot v11`（实现端与应用端）、`Milky 1.3` 与 `OICQ` 协议模块。
- **Rust 实现（[TRSSo/philia-rs](https://github.com/TRSSo/philia-rs)）**：基于 Rust Edition 2024 的模块化 Cargo Workspace（含 `philia-util`、`philia-connect`、`philia-protocol`、`philia-onebot`、`philia-milky`、`philia-oicq`、`philia-plugin`、`philia-project` 及 `philia-rs` CLI），配套应用端模板 [`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template)，可跨语言直连通信并共用同一套 `config.yml`（详见 [跨语言互通与兼容性](./interop.md)）。

## 交流群

Philia 持续迭代中，欢迎用户与开发者加入交流：

- [用户(897643592)](https://qm.qq.com/q/7NxbviGbj)
- [开发者(833565573)](https://qm.qq.com/q/oFJR8VVECA)
- [协议制定(1054037099)](https://qm.qq.com/q/8nE2rYh3aM)
- [机器人(907431599)](https://qm.qq.com/q/oCBOrfE29U)
