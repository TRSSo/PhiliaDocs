---
dir: { order: 9 }
title: 应用端插件
icon: code
order: 1
category:
  - 开发指南
  - 应用协议
  - 应用端插件
---

Philia 提供原生的双语言应用端插件开发体系，所有插件统一放置在工作区的 `plugin/`（兼容 `plugins/`）目录下，共享同一套 `philia.yml` 清单 Schema、`Project/App/<实例名>/config.yml` 配置规范与 WebUI / TUI 托管生命周期：

- **[TypeScript 插件开发](./ts.md)**：基于 `"philia/plugin"`（`createPlugin` 函数式构建器与 `Plugin` 基类），配套官方模板 [`TRSSo/Philia-App-Template`](https://github.com/TRSSo/Philia-App-Template)，实战工程可参考 [`TRSSo/Philia-App-Yunzai`](https://github.com/TRSSo/Philia-App-Yunzai) 与 [`TRSSo/Philia-WebUI`](https://github.com/TRSSo/Philia-WebUI)。
- **[Rust 插件开发](./rust.md)**：基于 `philia-plugin`（`PluginBuilder` 与 `Plugin` 特征），支持编译为无运行时依赖的独立原生二进制或作为库嵌入，配套官方模板 [`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template)，实战工程可参考 [`TRSSo/philia-rs-app-gscore`](https://github.com/TRSSo/philia-rs-app-gscore)。

<Catalog />
