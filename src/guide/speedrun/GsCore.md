---
title: 接入 GsCore（早柚核心）
icon: circle-info
order: 4
category:
  - 使用指南
  - 速通教程
  - GsCore
---

通过官方应用端插件 **`philia-rs-app-gscore`**，可以把你在 Philia 里登录的 QQ（无论是 [ICQQ](./ICQQ.md)、[NapCat / OneBot](./OneBot.md) 还是 Milky）接到 **GsCore（早柚核心）**，使用 `GenshinUID`、`StarRailUID`、`ZZZUID`、`WutheringUID` 等游戏辅助插件。

它支持两种用法：

- **连接已有 GsCore（最简单）**：你已经在本地或别的服务器跑了 GsCore，直接连过去即可。
- **内置托管 GsCore（免手动配环境）**：让插件帮你自动下载、安装和启动 GsCore，并在 WebUI 里直接看实时日志。

## 第一步：获取 `philia-rs-app-gscore`

你可以按自己顺手的方式二选一：

1. **在 WebUI 或命令行一键安装（推荐）**：打开 Philia-WebUI 的 **插件市场**，找到 `philia-rs-app-gscore`（GsCore 早柚核心桥接与托管器）一键安装并创建项目；也可以在终端里运行 `philia-rs tui` 进行安装与创建项目。
2. **下载预编译可执行文件**：打开 [philia-rs-app-gscore Releases](https://github.com/TRSSo/philia-rs-app-gscore/releases)，按你的系统（Windows / Linux / macOS）下载对应版本解压即可。

## 第二步：选择连接方式并填写配置

先确保你的实现端（[ICQQ](./ICQQ.md) 或 [NapCat / OneBot](./OneBot.md)）已经创建并正常启动。然后在 WebUI 的项目配置表单里（或直接编辑该项目的 `config.yml`），按下面两种方式二选一填写 `gscore` 部分：

### 方式一：连接已有的外部 GsCore（最简单）

如果你已经部署好了 GsCore，只需把运行模式选为 `external` 并填好连接地址：

```yaml
gscore:
  mode: external
  ws_url: ws://127.0.0.1:8765/ws/philia
  # 把你的 QQ 号填进主人列表，方便在聊天里使用管理员指令
  masters:
    - "你的QQ号"
  # 如果 GsCore 在另一台服务器或开启了连接口令，再填写下面这一项
  # ws_token: your_token_here
```

保存并启动项目，看到日志提示已连接后，就能在群里或私聊里正常使用 GsCore 的指令了。

### 方式二：内置全自动安装与托管 GsCore（免手动配环境）

如果你还没装过 GsCore（电脑上已安装 `git` 和 `uv`），不想自己手动克隆代码和配环境，可以把运行模式选为 `managed`：

```yaml
gscore:
  mode: managed
  # 代码下载源可选：cnb（国内推荐）、github、gitcode、gitee
  git_source: cnb
  # Python 依赖镜像可选：aliyun、tuna、tencent、ustc 或 official
  pypi_index: aliyun
  # 把你的 QQ 号填进主人列表
  masters:
    - "你的QQ号"
  # 可选：首次启动前自动预装的 GsCore 插件
  preload_plugins:
    - GenshinUID
```

1. 保存配置后直接 **启动项目**，插件会自动按你选的源下载 GsCore、安装依赖并启动服务。
2. 启动过程中可以在 **Philia-WebUI 的实时日志** 中查看安装进度和 GsCore 运行日志。
3. 就绪后，管理员或主人在聊天里发送下面的指令即可随时查看状态、安装插件或重启 GsCore：

```text
/gscore status
/gscore install GenshinUID
/gscore restart
```

你也可以直接在聊天里对 GsCore 发送它自带的中文管理指令（例如 `core安装插件 GenshinUID`、`core重启`），托管器会自动识别并完成平滑重启。

## 常见问题排查

- **启动后连不上外部 GsCore？**
  请先确认 GsCore 本身已经在运行、端口（默认 `8765`）没有被防火墙拦截，且 `ws_url` 地址与协议（`ws://` 或 `wss://`）填写正确；如果跨机连接，记得确认两边填写了相同的 `ws_token`。
- **托管模式安装比较慢或下载失败怎么办？**
  程序严格使用你选定的下载源，不会在后台偷偷切换其他镜像。国内网络建议在配置中把 `git_source` 设为 `cnb`，把 `pypi_index` 设为 `aliyun` 或 `tuna` 后重新启动项目重试。
- **修改配置后需要重启实现端（QQ 登录端）吗？**
  不需要。实现端保持在线即可，修改 `philia-rs-app-gscore` 配置后只需重启该应用项目。
