---
title: 接入 Yunzai（云崽）
icon: circle-info
order: 2
category:
  - 使用指南
  - 速通教程
  - Yunzai
---

Philia 提供两种方式把你登录好的 QQ（无论是 [ICQQ](./ICQQ.md)、[NapCat / OneBot](./OneBot.md) 还是 Milky）接入 **[TRSS-Yunzai](https://github.com/TimeRainStarSky/Yunzai)**，畅玩 `miao-plugin`、`Guoba-Plugin`、`yenai-plugin` 等云崽插件：

- **路线一：使用应用端插件 `Philia-App-Yunzai`（推荐）**：在 Philia-WebUI 插件市场一键安装，支持**全自动下载、配置并守护 TRSS-Yunzai**（免手动装云崽和桥接插件，直接在 WebUI 看实时日志、在聊天里发 `/yunzai` 或 `/云崽` 装插件与重启），也支持连接外部已运行的 Yunzai。
- **路线二：已有独立 Yunzai 直接装 `Yunzai-Philia-Plugin`**：如果你手头已经跑着一套独立的 TRSS-Yunzai，不想由 Philia 托管进程，直接在云崽里装一个桥接插件连过来即可。

## 路线一：使用 `Philia-App-Yunzai` 一键托管（推荐）

::: tip 环境准备（仅托管模式需要）
使用全自动托管模式（`managed`）前，请确认运行机器上已安装 `git`、`Node.js (>= 24)`、`pnpm` 以及 **Redis**（本地 `6379` 端口已在运行，或系统已安装 `redis-server` 供云崽启动时自动拉起）。
:::

### 第一步：安装 `Philia-App-Yunzai`

按顺手的方式任选其一：

1. **在 WebUI 插件市场一键安装（最省心）**：打开 Philia-WebUI 左侧的 **插件** 页面，在 **插件市场** 中找到 **`Philia-App-Yunzai`** 点击 **安装**，随后即可新建该项目。
2. **命令行手动安装预编译版**：在 `Philia` 主目录下执行：

::: code-tabs#app-yunzai-install

@tab Gitee（国内推荐）

```sh
git clone -b lib --depth 1 https://gitee.com/TRSSo/Philia-App-Yunzai plugin/Philia-App-Yunzai
pnpm i -P
```

@tab GitHub（国外推荐）

```sh
git clone -b lib --depth 1 https://github.com/TRSSo/Philia-App-Yunzai plugin/Philia-App-Yunzai
pnpm i -P
```

@tab GitCode

```sh
git clone -b lib --depth 1 https://gitcode.com/TRSSo/Philia-App-Yunzai plugin/Philia-App-Yunzai
pnpm i -P
```

:::

### 第二步：新建应用项目并填写配置

先确保你的实现端（[ICQQ](./ICQQ.md) 或 [NapCat / OneBot](./OneBot.md)）已经创建并正常启动。接着在 WebUI **概览 → 新建项目** 中选择应用端 **`Philia-App-Yunzai`**（目标实现端勾选刚才启动好的 QQ 实现端），按需选择下面两种运行模式之一：

#### 方式 A：内置全自动安装与托管 Yunzai（`managed`，最省心）

如果你还没有部署过云崽，保持默认的托管模式（`managed`）即可：

```yaml
yunzai:
  mode: managed
  # 代码下载源可选：gitee（国内推荐）、github、gitcode
  git_source: gitee
  # 依赖镜像可选：default（使用云崽自带国内镜像）、npmmirror、tencent、official
  npm_registry: default
  # 填入你的 QQ 号，自动写入云崽主人列表并允许在聊天中使用 /yunzai 管理指令
  masters:
    - "你的QQ号"
  # 可选：首次启动前自动预装的云崽插件（支持预设名、owner/repo 或完整 Git 地址）
  preload_plugins:
    - miao-plugin
```

1. 保存配置后点击 **启动**，插件会自动从你选定的源拉取 `TRSS-Yunzai` 与桥接插件、安装依赖并自动写好全套连接配置（无需手动编辑云崽配置文件）。
2. 启动过程中可以直接在 **Philia-WebUI 的实时日志** 页面查看克隆进度和云崽运行输出。
3. 云崽启动完成后，主人在群聊或私聊里发送 `/yunzai`（或 `/云崽`）即可随时在线管理。

#### 方式 B：连接外部已运行的 Yunzai（`external`）

如果你已经在别处跑着一套安装了 `Yunzai-Philia-Plugin` 的 TRSS-Yunzai，并希望通过 `Philia-App-Yunzai` 统一桥接多账号或在聊天里查看桥接状态，可切换为外部模式（`external`）：

1. 先在外部 Yunzai 的 `config/Philia.yaml`（或锅巴面板的 `Yunzai-Philia-Plugin` 配置）中开启一条 **`Server`** 监听连接（例如 `type: Socket`、`role: Server`、监听 `127.0.0.1:2537`；跨服务器连接建议选 `WebSocket` 并设置密码）。
2. 在 `Philia-App-Yunzai` 配置里填上对应的地址与端口：

```yaml
yunzai:
  mode: external
  bridge_type: Socket # 跨机若选了 WebSocket 则填 WebSocket
  bridge_host: 127.0.0.1
  bridge_port: 2537
  masters:
    - "你的QQ号"
  # 如果外部 Yunzai 设置了连接密码，取消注释并填上相同密码
  # bridge_token: "你的连接密码"
```

### 聊天管理指令速查（`/yunzai` 与 `/云崽` 通用）

配置在 `masters` 中的主人（或 Philia 管理员）可在聊天中直接发送以下指令（即使云崽正在安装或意外停止也能正常响应）：

| 指令                                 | 实际作用                                                                                           |
| ------------------------------------ | -------------------------------------------------------------------------------------------------- |
| `/yunzai` 或 `/yunzai status`        | 查看当前运行模式、在线桥接账号数、进程状态与已装插件数量（中文可用 `/云崽 状态`）                  |
| `/yunzai logs [行数]`                | 查看托管云崽最近 N 行（默认 15 行，最多 50 行）运行日志（中文可用 `/云崽 日志`）                   |
| `/yunzai plugins`                    | 查看已安装的云崽插件与一键预设列表（`miao-plugin`、`Guoba-Plugin`、`yenai-plugin`、`TRSS-Plugin`） |
| `/yunzai install <插件名或Git地址>`  | 在线按所选源安装预设插件、`owner/repo` 或完整 Git 仓库（例如 `/yunzai install Guoba-Plugin`）      |
| `/yunzai update [core\|all\|插件名]` | 更新云崽核心（`core`）、全部已装插件（`all`）或指定插件并自动平滑重启                              |
| `/yunzai remove <插件名>`            | 卸载指定的第三方云崽插件（内置核心插件自动受保护）                                                 |
| `/yunzai restart` / `stop` / `start` | 平滑重启、停止或重新启动托管的云崽进程（若触发连续崩溃保护，发 `start` 可一键恢复）                |

## 路线二：已有独立 Yunzai 直接装 `Yunzai-Philia-Plugin` 直连

如果你已经有一套独立维护的 TRSS-Yunzai，不需要在 Philia 里多建一个应用端项目，可以直接在云崽里装上 **`Yunzai-Philia-Plugin`** 连向 Philia 的实现端。

### 第一步：确保 Philia 实现端已启动

先按 [ICQQ 登录 QQ](./ICQQ.md) 或 [NapCat / OneBot 接入](./OneBot.md) 在 Philia 里建好你的实现端项目并**启动成功**。实现端 `philia` 通信部分保持默认的 **`Socket`** + **`服务端（Server）`** 即可（跨服务器连接则选 `WebSocket` + `Server` 并设好端口与 `access_token` 密码）。

### 第二步：在 Yunzai 中安装桥接插件

打开 **Yunzai 根目录**终端，克隆插件并链接到你的 Philia 安装目录（把命令里的 `/你的/Philia安装路径` 换成真实路径，例如 `../Philia` 或 `/opt/philia`）：

::: code-tabs#install

@tab Gitee（国内推荐）

```sh
git clone --depth 1 https://gitee.com/TRSSo/Yunzai-Philia-Plugin plugins/Philia-Plugin
cd plugins/Philia-Plugin
pnpm i philia@link:/你的/Philia安装路径
cd ../..
```

@tab GitHub（国外推荐）

```sh
git clone --depth 1 https://github.com/TRSSo/Yunzai-Philia-Plugin plugins/Philia-Plugin
cd plugins/Philia-Plugin
pnpm i philia@link:/你的/Philia安装路径
cd ../..
```

@tab GitLab

```sh
git clone --depth 1 https://gitlab.com/TRSSo/Yunzai-Philia-Plugin plugins/Philia-Plugin
cd plugins/Philia-Plugin
pnpm i philia@link:/你的/Philia安装路径
cd ../..
```

@tab GitCode

```sh
git clone --depth 1 https://gitcode.com/TRSSo/Yunzai-Philia-Plugin plugins/Philia-Plugin
cd plugins/Philia-Plugin
pnpm i philia@link:/你的/Philia安装路径
cd ../..
```

:::

### 第三步：添加连接（网页锅巴面板或后台命令二选一）

- **在锅巴面板（`Guoba-Plugin`）网页上配置**：打开锅巴后台 → 插件配置 → **`Yunzai-Philia-Plugin`**，新增一条连接（同机选 `Socket` + `Client` 并填实现端套接字路径；跨机选 `WebSocket` + `Client` 填 `ws://IP:端口` 及相同密码），点击 **保存** 即可免重启热生效。
- **在 Yunzai 控制台或主人私聊发指令配置**：启动 Yunzai 后输入 `#Philia设置`，按提示依次选择 `Socket` → `客户端（Client）` → 选择自动扫描出的 Philia 实现端项目即可秒连上线。

独立直连模式下的日常指令：

| 指令           | 实际作用                                                                             |
| -------------- | ------------------------------------------------------------------------------------ |
| `#Philia设置`  | 打开交互式向导，添加新的 Philia 连接（支持同时接入多个 QQ 号）                       |
| `#Philia连接`  | 查看当前已配置的所有连接序号、在线状态（`在线` / `重连中` / `离线`）以及后端协议类型 |
| `#Philia重连`  | 一键重连所有连接；也可带序号如 `#Philia重连1` 只重连第 1 条连接                      |
| `#Philia删除1` | 立即断开并删除第 1 条连接配置（序号以 `#Philia连接` 查到的为准）                     |

## 常见问题排查

- **托管模式首次安装下载慢或拉取失败怎么办？**
  插件严格使用你在配置里选定的 `git_source` 下载源，不会在后台偷偷切换到其他镜像。国内网络建议在配置中把 `git_source` 设为 `gitee`、`npm_registry` 保持 `default` 或 `npmmirror`，保存后重新启动项目即可断点续装。
- **托管模式启动时报 Redis 连接失败？**
  TRSS-Yunzai 运行依赖 Redis。请确认本地 Redis 服务已在 `127.0.0.1:6379` 启动，或者在系统中安装好 `redis-server`（Windows 用户可启动 Redis 服务或使用 Memurai / WSL Redis）后再启动项目。
- **Philia 实现端（QQ 登录端）重启后需要重启 Yunzai 吗？**
  不需要。无论是 `Philia-App-Yunzai` 还是独立直连的 `Yunzai-Philia-Plugin`，实现端重启后都会自动重连并恢复消息收发。
- **在 Philia-WebUI 里怎么查看连接和运行状态？**
  使用路线一（`Philia-App-Yunzai`）时，可以直接在 WebUI 的 **项目** 页查看实时日志、启停状态与资源占用，并在 **拓扑** 页看到完整的桥接链路；使用路线二独立直连时，打开 **拓扑** 页也能直观看到标有 `TRSS-Yunzai` 的外部节点连在对应的实现端上。
