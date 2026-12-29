---
dir: { order: 2 }
title: 安装指南
icon: lightbulb
order: 1
category:
  - 使用指南
---

日常使用推荐直接用**一键安装程序 / 一键脚本**，几分钟即可连同网页控制台（WebUI）一起装好。

::: tip 其他部署方式

- 服务器体积敏感、不想装 Node.js：看 [轻量单文件版（philia-rs）](./rust.md)。
- 用 Docker、1Panel 面板或需要 Linux 开机自启：看 [Docker、1Panel 与开机自启](./docker.md)。

:::

## 一键安装（推荐）

::: tabs#program

@tab Windows

前往下载安装包（国内推荐 GitCode，国外推荐 GitHub）：

- [GitCode 下载（国内推荐）](https://gitcode.com/TRSSo/Philia-Windows-Installer/releases)
- [GitHub 下载（国外推荐）](https://github.com/TRSSo/Philia-Windows-Installer/releases)

提供两种格式，任选其一：

- **安装版（`.sfx.exe`）**：双击选择安装位置与下载源（国内选 Gitee），装完自动在桌面生成 **`Philia WebUI`**、**`Philia TUI`**、**`Philia 命令行`** 快捷方式，并在开始菜单生成 **`Philia 更新`**（后续点一下即可原地更新代码，不用重下安装包）。
- **便携版（`.win-appimg.exe`）**：单文件免解压，放到任意空文件夹双击即可按提示选源安装并运行。

@tab Linux / macOS

打开终端，按服务器所在网络复制一条执行即可（默认同时装好 `Philia` 与网页控制台 `Philia-WebUI`）：

```sh
# 国内服务器推荐（走 Gitee 源）
curl -fsSL https://p.trss.me/install.sh | sh -s -- --source gitee --mode ts --with-webui

# 海外服务器推荐（走 GitHub 源）
curl -fsSL https://p.trss.me/install.sh | sh -s -- --source github --mode ts --with-webui

# 低配服务器 / 免 Node.js 单文件版（下载 philia-rs 原生程序）
curl -fsSL https://p.trss.me/install.sh | sh -s -- --source github --mode rs
```

常用附加参数：

- **指定安装目录**：在末尾加 `--dir /opt/philia`
- **顺便配好 Linux 开机自启**：在末尾加 `--service system`（root 用户）或 `--service user`（普通用户）
- **后续一键更新（自动保留配置与数据）**：
  ```sh
  curl -fsSL https://p.trss.me/install.sh | sh -s -- --dir <你的安装目录> --update
  ```

:::

## 手动安装

如果不想用一键脚本，也可以自己装好环境后手动拉取：

1. 安装 **[Node.js](https://nodejs.org/zh-cn/download/current)**（**必须 v24 或更高版本**，装完用 `node -v` 确认）
2. 安装 **[Git](https://git-scm.com/downloads)** 与 **pnpm**：
   ```sh
   npm i -g pnpm
   ```
3. 选一个能顺畅访问的源，拉取主程序与网页控制台：

::: code-tabs#install

@tab Gitee（国内推荐）

```sh
git clone -b lib --depth 1 https://gitee.com/TRSSo/Philia
cd Philia
git clone -b lib --depth 1 https://gitee.com/TRSSo/Philia-WebUI plugin/Philia-WebUI
pnpm i -P
```

@tab GitHub（国外推荐）

```sh
git clone -b lib --depth 1 https://github.com/TRSSo/Philia
cd Philia
git clone -b lib --depth 1 https://github.com/TRSSo/Philia-WebUI plugin/Philia-WebUI
pnpm i -P
```

@tab GitLab

```sh
git clone -b lib --depth 1 https://gitlab.com/TRSSo/Philia
cd Philia
git clone -b lib --depth 1 https://gitlab.com/TRSSo/Philia-WebUI plugin/Philia-WebUI
pnpm i -P
```

@tab GitCode

```sh
git clone -b lib --depth 1 https://gitcode.com/TRSSo/Philia
cd Philia
git clone -b lib --depth 1 https://gitcode.com/TRSSo/Philia-WebUI plugin/Philia-WebUI
pnpm i -P
```

:::

## 启动与日常命令

装好之后，在 `Philia` 目录下任选网页或终端菜单启动：

```sh
# 方式 1：启动网页管理面板并自动打开浏览器（最直观）
node . webui --open

# 方式 2：启动终端交互菜单（适合纯命令行 SSH 环境）
node . tui
```

常用命令速查：

| 命令                     | 用途                                                                                |
| ------------------------ | ----------------------------------------------------------------------------------- |
| `node . webui [--open]`  | 启动网页控制台（默认 `http://127.0.0.1:2530`；服务器开放外网可加 `--host 0.0.0.0`） |
| `node . tui`             | 打开终端上下键交互菜单，创建、启动、停止项目或查看日志                              |
| `node . run <项目目录>`  | 在当前窗口直接运行某个项目（例如 `node . run Project/Impl/QQ`，按 `Ctrl+C` 停止）   |
| `node . plugin list`     | 查看已安装的插件（支持 `update` 更新、`remove` 卸载）                               |
| `node . service systemd` | 生成 Linux `systemd` 开机自启服务配置                                               |

下一步建议直接看：

- 想在网页上点点鼠标配好机器人：[WebUI 网页控制台教程](../manager/webui.md)
- 想马上把 QQ 或 Yunzai 接进来：[速通教程](../speedrun/README.md)

<Catalog />
