---
dir: { order: 2 }
title: 安装指南
icon: lightbulb
order: 1
category:
  - 使用指南
---

使用项目建议选择安装程序安装，开发请使用手动安装。

::: tip
- 如需使用 Rust 原生实现（`TRSSo/philia-rs`），请参阅 [Rust 实现安装与 CLI](./rust.md)。
- 如需使用 Docker Compose、1Panel 或 `systemd` 进行生产部署（含 WebUI 反向代理配置），请参阅 [Docker、1Panel 与 systemd 部署](./docker.md)。
:::

## 安装程序

::: tabs#program

@tab Windows

[GitHub 下载](https://github.com/TRSSo/Philia-Windows-Installer/releases) [GitCode 下载](https://gitcode.com/TRSSo/Philia-Windows-Installer/releases)

@tab Linux

```sh
# 显式指定源（github | gitee | gitlab | gitcode，不做静默切换）
curl -fsSL https://p.trss.me/install.sh | sh -s -- --source github --mode ts --with-webui
```

支持 `--mode ts|rs`、`--dir <目录>`、`--service none|user|system` 以及 `--update`（就地更新并保留 `Project/` 与 `Log/`）。

:::

## 环境安装

1. [Node.js](https://nodejs.org) 安装 https://nodejs.org/zh-cn/download/current

::: important
由于使用了最新特性，请安装 v24 以上版本。
:::

2. [pnpm](https://pnpm.io) 安装 https://pnpm.io/zh/installation

```sh
npm i -g pnpm
```

3. [Git](https://git-scm.com) 安装 https://git-scm.com/downloads

## 项目安装

4. 终端进入准备安装项目的位置，克隆项目并安装依赖

::: code-tabs#install

@tab GitHub（国外推荐）

```sh
git clone -b lib --depth 1 https://github.com/TRSSo/Philia
cd Philia
pnpm i -P
```

@tab Gitee（国内推荐）

```sh
git clone -b lib --depth 1 https://gitee.com/TRSSo/Philia
cd Philia
pnpm i -P
```

@tab GitLab

```sh
git clone -b lib --depth 1 https://gitlab.com/TRSSo/Philia
cd Philia
pnpm i -P
```

@tab GitCode

```sh
git clone -b lib --depth 1 https://gitcode.com/TRSSo/Philia
cd Philia
pnpm i -P
```

@tab 开发

```sh
git clone -b dev --single-branch https://github.com/TRSSo/Philia
cd Philia
pnpm i
pnpm build
```

:::

## 启动与命令说明

5. 启动交互式项目管理器

```sh
node . tui
```

TypeScript 实现（`TRSSo/Philia`）支持的命令行入口如下：

| 命令                                          | 说明                                                            |
| --------------------------------------------- | --------------------------------------------------------------- |
| `node . tui`                                  | 启动终端交互式项目管理器（TUI），支持创建、启停及管理项目       |
| `node . run <项目路径>`                       | 在前台直接启动指定目录（包含 `config.yml`）的实现端或应用端项目 |
| `node . tty`                                  | 启动内置终端调试实现端（数据与缓存默认位于 `Project/TTY`）      |
| `node . service systemd [--write]`            | 生成（或直接写入）Linux `systemd` 守护服务单元文件              |
| `node . help` / `node . -h` / `node . --help` | 查看命令行帮助信息                                              |

开发模式下常用构建与测试命令：

```sh
pnpm build # 编译 TypeScript 产物至 lib/
pnpm test  # 运行单元测试与协议兼容性测试
```

<Catalog />
