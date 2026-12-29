---
title: 轻量单文件版 (philia-rs)
icon: lightbulb
order: 3
category:
  - 使用指南
---

`philia-rs` 是官方提供的轻量级单文件运行版，**不需要安装 Node.js，也不需要安装 Rust 编译环境**，内存占用极低，非常适合小内存云服务器、软路由、树莓派或纯静态容器。它的 `Project/` 配置目录与标准版完全通用。

## 1. 下载程序

### 方式 A：Linux / macOS 一键脚本下载

```sh
curl -fsSL https://p.trss.me/install.sh | sh -s -- --source github --mode rs
```

### 方式 B：手动下载可执行文件

前往 [GitHub Releases](https://github.com/TRSSo/philia-rs/releases) 下载对应系统的单个文件：

- **Windows 64 位**：`philia-rs-windows-x64.exe`（改名为 `philia-rs.exe` 方便敲命令）
- **Linux x86_64**：`philia-rs-linux-x64`
- **Linux ARM64（树莓派 / ARM 云主机）**：`philia-rs-linux-arm64`
- **macOS Apple Silicon**：`philia-rs-macos-arm64`

Linux / macOS 下载后赋予可执行权限即可直接运行：

```sh
mv philia-rs-linux-x64 philia-rs
chmod +x philia-rs
./philia-rs --version
```

（可选）如果同时下载了发布页里的 `sha512sums.txt`，可用 `sha512sum -c sha512sums.txt --ignore-missing` 校验文件有没有下坏。

## 2. 创建项目与日常运行

找一个空目录存放你的机器人数据（例如 `/opt/philia`），进入该目录后执行：

```sh
# 打开终端交互菜单（创建 OneBotv11 / Milky 等实例、启停项目、看日志）
./philia-rs tui

# 或者直接启动网页管理面板（即使机器上没装 Node.js 也能直接打开基础运维面板）
./philia-rs webui --host 127.0.0.1 --port 2530
```

## 3. 常用命令速查

| 命令                                             | 用途                                                   |
| ------------------------------------------------ | ------------------------------------------------------ |
| `philia-rs tui`                                  | 打开终端交互管理菜单                                   |
| `philia-rs webui [--host 0.0.0.0] [--port 2530]` | 启动网页管理控制台                                     |
| `philia-rs list`                                 | 列出当前目录下所有项目实例与插件状态                   |
| `philia-rs start Project/Impl/NapCat`            | 在后台启动指定项目（退出 SSH 也不会停）                |
| `philia-rs stop Project/Impl/NapCat`             | 停止后台运行中的项目                                   |
| `philia-rs run Project/Impl/NapCat`              | 在当前窗口前台运行（方便直接看报错，按 `Ctrl+C` 停止） |
| `philia-rs check Project/Impl/NapCat`            | 检查 `config.yml` 有没有填错格式或端口                 |
| `philia-rs service systemd --write`              | 生成并写入 Linux `systemd` 开机自启服务                |

::: tip 调整终端日志详细程度
排查连接不上等问题时，可以在命令前加 `PHILIA_LOG=debug` 查看详细通信过程，例如：
`PHILIA_LOG=debug ./philia-rs run Project/Impl/NapCat`
:::
