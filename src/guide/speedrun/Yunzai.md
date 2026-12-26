---
title: 接入 Yunzai（云崽）
icon: circle-info
order: 2
category:
  - 使用指南
  - 速通教程
  - Yunzai
---

通过官方桥接插件 **`Yunzai-Philia-Plugin`**，可以把你在 Philia 里登录的 QQ（无论是 [ICQQ](./ICQQ.md)、[NapCat / OneBot](./OneBot.md) 还是 Milky）直接接入 **[TRSS-Yunzai](https://github.com/TimeRainStarSky/Yunzai)**，畅玩 `miao-plugin`、`yenai-plugin`、`ai-chat-plugin` 等全套云崽插件。

## 第一步：先在 Philia 里建好并启动实现端

1. 先按 [ICQQ 登录 QQ](./ICQQ.md) 或 [NapCat / OneBot 接入](./OneBot.md) 在 Philia 里建好你的实现端项目并**启动成功**。
2. 创建实现端时，`philia` 通信部分保持默认的 **`Socket`** + **`服务端（Server）`** 即可（如果是两台不同服务器跨机连接，选 `WebSocket` + `Server` 并设好端口与 `access_token` 密码）。

## 第二步：在 Yunzai 中安装桥接插件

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

## 第三步：添加连接（网页锅巴面板或后台命令二选一）

### 方式 A：在锅巴面板（Guoba-Plugin）网页上直接配（推荐）

如果你装了锅巴插件，启动 Yunzai 后直接打开锅巴网页后台：
1. 在插件配置中找到 **`Yunzai-Philia-Plugin`**。
2. 在连接列表里新增一条连接：
   - **同机连接**：类型选 `Socket`，角色选 `Client`，路径填 Philia 实现端里的套接字文件（或先用下方 `#Philia设置` 自动扫描选择）。
   - **跨机连接**：类型选 `WebSocket`（填 `ws://IP:端口`）或 `Socket`（填 `tcp://IP:端口`），角色选 `Client`；如果 Philia 那边设了 `access_token`，在密码栏填上同一个密码。
3. 点击 **保存**，无需重启 Yunzai，连接会立即热生效上线！

### 方式 B：在 Yunzai 控制台或主人私聊发指令配置

启动 Yunzai 后，在控制台（或用已在线的其他主人号）输入：

```text
#Philia设置
```

按提示依次选择：`Socket` → `客户端（Client）` → 选择自动扫描出来的那个 Philia 实现端项目即可秒连上线。

## 日常管理指令速查

| 指令 | 实际作用 |
| --- | --- |
| `#Philia设置` | 打开交互式向导，添加新的 Philia 连接（支持同时接入多个 QQ 号） |
| `#Philia连接` | **查看**当前已配置的所有连接序号、在线状态（`在线` / `重连中` / `离线`）以及后端协议类型 |
| `#Philia重连` | 一键重连所有连接；也可带序号如 `#Philia重连1` 只重连第 1 条连接 |
| `#Philia删除1` | 立即断开并删除第 1 条连接配置（序号以 `#Philia连接` 查到的为准） |

## 常见问题排查

- **Philia 实现端重启后需要重启 Yunzai 吗？**
  不需要。后端重启后 Yunzai 会自动重连并同步新的会话事件，不会出现“显示在线却收不到消息”的假死情况；如果网络抽风卡在重连等待，发一句 `#Philia重连` 即可立刻重拨。
- **在 Philia-WebUI 里能看到连上来的 Yunzai 吗？**
  可以。打开 Philia-WebUI 的 **拓扑** 页面，就能直观看到标有 `TRSS-Yunzai` 的外部节点正连在哪个实现端上。
