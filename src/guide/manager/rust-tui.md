---
title: Rust 插件安装与混跑
icon: lightbulb
order: 6
category:
  - 使用指南
---

无论是标准版（`node . tui` / `Philia-WebUI`）还是轻量版（`philia-rs tui`），都直接支持把 **TypeScript 插件** 和 **Rust 插件** 放在同一个 `plugin/` 目录下一起管理运行。

## 怎么安装并运行一个 Rust 插件？

### 情况一：作者提供了预编译好的二进制包（无需装 Rust 编译器）

1. 去插件发布页下载对应你系统的压缩包或可执行文件，解压放到 `Philia/plugin/<插件名>/` 目录下（确保里面带有 `philia.yml` 和可执行文件，Linux / macOS 下记得 `chmod +x` 赋权）。
2. 打开 [WebUI](./webui.md) 或 `node . tui` → **创建项目**，列表里就会直接出现带 `[Rust]` 标记的插件。
3. 按提示填好配置并点击 **启动**，之后看日志、停机、重启都和普通插件完全一样。

### 情况二：从源码安装（机器上需装有 Rust `cargo`）

1. **在 WebUI 中**：进入 **插件** 页面，克隆或安装 Rust 插件后点击卡片上的 **编译构建**（首次启动或拉取更新时也可自动编译）。
2. **在 `node . tui` 中**：进入 **`📦 插件管理`**，选择克隆对应 Rust 插件仓库并执行编译。
3. **在 `philia-rs` 命令行中**：
   ```sh
   # 编译单个插件（或填 all 编译全部 Rust 插件）
   philia-rs plugin build <插件名>

   # 查看已识别到的插件并启动实例
   philia-rs plugin list
   philia-rs start Project/App/<你的实例名>
   ```

::: tip 启动顺序小贴士
如果这个 Rust 插件配置的是 `Client`（客户端）去连你的实现端，**请先启动实现端（`Server`），再启动这个 Rust 插件**。启动连上之后，中途哪怕实现端重启，它也会在后台自动重连。
:::

::: info 开发者文档
如果你想自己新建一个 Rust 插件工程，请看开发指南中的 [Rust 插件开发](../../dev/plugin/rust.md)。
:::
