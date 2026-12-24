---
title: 安装插件
icon: lightbulb
order: 2
category:
  - 使用指南
---

Philia 官方同时提供 TypeScript 与 Rust 两套应用端插件模板仓库，内置完全一致的 `config.yml` 配置规范与示例插件集（消息中间件、复读机、命令示例、群问候、事件与生命周期）。

::: tip
`TRSSo/Philia` 与 `TRSSo/philia-rs` 运行时均同时扫描工作区下的 **`plugin/<名称>`** 与 **`plugins/<名称>`** 目录（其中 TypeScript 插件如需共享根 `pnpm` 工作区依赖，建议放在 `pnpm-workspace.yaml` 声明的 `plugin/<名称>` 下）。除了手动 `git clone` 外，也可直接在 `node . tui` 主菜单进入 **`📦 插件管理`** 一键从镜像源克隆或生成 TypeScript / Rust 插件脚手架，详见 [Rust 项目与 TUI 协同管理](../manager/rust-tui.md)。
:::

## TypeScript 插件模板（`Philia-App-Template`）

在已安装的 `Philia` 根目录终端执行以下命令，将 [`TRSSo/Philia-App-Template`](https://github.com/TRSSo/Philia-App-Template) 克隆至 `plugin/` 工作区目录：

::: code-tabs#install

@tab GitHub（国外推荐）

```sh
git clone -b lib --depth 1 https://github.com/TRSSo/Philia-App-Template plugin/template
pnpm i -P
```

@tab Gitee（国内推荐）

```sh
git clone -b lib --depth 1 https://gitee.com/TRSSo/Philia-App-Template plugin/template
pnpm i -P
```

@tab GitLab

```sh
git clone -b lib --depth 1 https://gitlab.com/TRSSo/Philia-App-Template plugin/template
pnpm i -P
```

@tab GitCode

```sh
git clone -b lib --depth 1 https://gitcode.com/TRSSo/Philia-App-Template plugin/template
pnpm i -P
```

@tab 开发

```sh
git clone https://github.com/TRSSo/Philia-App-Template plugin/template
pnpm i
pnpm --dir plugin/template run build
pnpm --dir plugin/template test
```

:::

安装完成后，运行 `node . tui` 选择「创建项目 → 应用端 → `template`」生成配置并启动（或执行 `node . run Project/App/<项目名>` 前台运行）。插件编写方式详见 [TypeScript 应用端插件开发](../../dev/plugin/README.md)。

## Rust 插件模板（`philia-rs-app-template`）

[`TRSSo/philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template) 基于 `philia-rs` 构建，可独立编译为原生可执行程序连接任意 TypeScript 或 Rust 实现端，也可作为库（Library Crate）嵌入自有 Rust 工程：

- **下载预编译二进制**：前往 [GitHub Releases](https://github.com/TRSSo/philia-rs-app-template/releases) 下载对应平台的 `philia-rs-app-template-<平台>` 可执行文件（支持 Windows x64、macOS arm64、Linux x64、Linux arm64）。
- **从源码编译与初始化**：

```sh
git clone https://github.com/TRSSo/philia-rs-app-template
cd philia-rs-app-template
cargo build -r

# 查看内置注册的插件列表
cargo run -r -- plugins

# 生成带自动 ULID 的默认 config.yml、校验配置并启动（可通过 RUST_LOG=debug 调整终端日志级别）
cargo run -r -- init Project/App/Template --rpc-type websocket --role client --target ws://127.0.0.1:9400
cargo run -r -- check Project/App/Template/config.yml
RUST_LOG=info cargo run -r -- run Project/App/Template
```

::: tip
TypeScript 与 Rust 在 Linux、Windows、macOS 全平台均支持本地 `--rpc-type socket`（如 `--target Impl/NapCat`）、`tcp://` 以及 `--rpc-type websocket` 直连互通；当 Rust 应用端作为 `Client` 启动时，请先启动 `Server` 角色一端。详见 [跨语言互通与兼容性](../../dev/interop.md) 与 [Rust 应用与插件开发](../../dev/app/rust.md)。
:::
