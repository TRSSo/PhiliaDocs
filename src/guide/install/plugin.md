---
title: 安装与管理插件
icon: lightbulb
order: 2
category:
  - 使用指南
---

Philia 的插件统一放在主目录下的 **`plugin/`** 文件夹中（既有负责登号的**实现端插件**如 `Philia-Impl-ICQQ`，也有负责聊天功能或生态托管的**应用端插件**如 `Philia-App-Yunzai`、`philia-rs-app-gscore`）。装完插件后，再去“新建项目”就能选到它。

## 方法一：在 WebUI 网页控制台一键安装（最省心）

1. 打开 WebUI，点击左侧导航栏（手机端为底部导航栏）的 **插件**。
2. 在 **插件市场** 中找到需要的插件（如 `Philia-Impl-ICQQ`、`Philia-App-Yunzai`、`philia-rs-app-gscore`、`ai-chat-plugin` 等），直接点击 **安装**，等待拉取完成即可。
3. **日常更新与卸载**：
   - 在“已安装插件”卡片上点击 **检查更新** 可查看是否有新版本，有更新时点击 **拉取更新** 即可。
   - 如果之前改乱了文件或遇到预编译分支重置提示，按界面提示点击重置恢复即可自动对齐官方最新版。
   - 不再使用的插件，先停止并删除正在使用它的项目实例，再点卡片上的 **卸载** 即可干净移除。

## 方法二：在终端 `node . tui` 菜单安装

如果你是通过 SSH 纯命令行管理服务器：

1. 在 `Philia` 目录执行 `node . tui`。
2. 选择主菜单的 **`📦 插件管理`**。
3. 选择要克隆的插件与下载源（国内选 `Gitee`，国外选 `GitHub`），完成后返回主菜单 **创建项目** 即可。

## 方法三：命令行手动安装与更新

也可以直接在 `Philia` 根目录下用 `git clone` 把插件拉到 `plugin/<插件名>` 目录，再执行一次 `pnpm i -P` 安装依赖。

例如手动安装 **ICQQ 协议端插件（`Philia-Impl-ICQQ`）**：

::: code-tabs#plugin-manual

@tab Gitee（国内推荐）

```sh
# 在 Philia 根目录下执行
git clone -b lib --depth 1 https://gitee.com/TRSSo/Philia-Impl-ICQQ plugin/Philia-Impl-ICQQ
pnpm i -P
```

@tab GitHub（国外推荐）

```sh
# 在 Philia 根目录下执行
git clone -b lib --depth 1 https://github.com/TRSSo/Philia-Impl-ICQQ plugin/Philia-Impl-ICQQ
pnpm i -P
```

:::

命令行批量查看、更新或卸载已装插件：

```sh
# 查看已安装的插件
node . plugin list

# 更新指定插件（或填 all 更新全部）
node . plugin update Philia-Impl-ICQQ

# 卸载指定插件
node . plugin remove Philia-Impl-ICQQ
```

::: info 想自己写插件？
本页只讲怎么**安装和使用**现成插件。如果你打算自己编写新的 TypeScript 或 Rust 插件，请看开发指南中的 [TypeScript 插件开发](../../dev/plugin/ts.md) 与 [Rust 插件开发](../../dev/plugin/rust.md)。
:::
