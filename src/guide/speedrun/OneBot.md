---
title: NapCat / OneBot 与 Milky 接入
icon: circle-info
order: 3
category:
  - 使用指南
  - 速通教程
  - OneBot
---

如果你已经在用 **NapCat**、**Lagrange**、**LLOneBot**（OneBot v11 协议）或 **Milky 1.3** 协议端，不需要额外装任何插件，Philia 原生自带这两套协议的接入与互相转换能力。

## 场景一：把 NapCat / LLOneBot / Lagrange 接入 Philia（最常用）

最稳妥的连法是让 Philia 监听一个本地端口，再让 NapCat 用**反向 WebSocket** 连过来：

### 1. 在 Philia 中创建 `OneBotv11` 实现端

在 [WebUI](../manager/webui.md) 点 **新建项目 → 实现端 → `OneBotv11`**（或新建 `Project/Impl/NapCat/config.yml`）：

```yaml
id: 01JSRMV07VY3B4H227FYWEMKM9
name: OneBotv11
server:
  type: ws-reverse      # 反向 WS：由 Philia 监听端口，等 NapCat 连过来
  path: 2536            # 监听端口号（本机可用 2536，别和其他软件冲突即可）
  access_token: "123456" # 建议设一个 Token，下一步在 NapCat 里填一样的
philia:
  name: Philia
  type: Socket
  role: Server
  path: Philia
```

保存并点击 **启动**。

### 2. 在 NapCat / LLOneBot 里添加反向 WebSocket

打开 NapCat 的网络配置，新增一个 **WebSocket 客户端（反向 WS）**：
- **URL**：填 `ws://127.0.0.1:2536`（如果两者在不同 Docker 容器里，把 `127.0.0.1` 换成宿主机或容器网络名）
- **Token**：填上面设的 `123456`

保存启用后，回到 Philia 日志就能看到连接成功提示，接下来就可以把 [Yunzai](./Yunzai.md) 或其他 Philia 应用插件连到这个 `Impl/NapCat` 上了！

*(反过来，如果你已经在 NapCat 里开了正向 WebSocket 服务端比如 `3001` 端口，那上面 Philia 配置里的 `server.type` 就选 `ws`，`server.path` 填 `ws://127.0.0.1:3001` 即可。)*

## 场景二：把 Milky 协议端转成 OneBot v11 给其他机器人框架用

手头只有支持 **Milky 1.3** 的协议端，但你想用的下游框架只认 **OneBot v11**？在 Philia 里建一头一尾两个项目就能无缝桥接：

1. **建一个 `Milky` 实现端**（`Project/Impl/MilkyBot/config.yml`）：
   ```yaml
   id: 01JSRQ10000000000000000001
   name: Milky
   server: http://127.0.0.1:3000
   access_token: "你的Milky密钥"
   philia:
     name: Philia
     type: Socket
     role: Server
     path: Philia
   ```
2. **再建一个 `OneBotv11` 应用端**（`Project/App/OB11Bridge/config.yml`）：
   ```yaml
   id: 01JSRQ10000000000000000002
   name: OneBotv11
   server:
     type: ws     # 对外开启标准 OneBot v11 正向 WS 端口 2537（若下游要反向连，改 ws-reverse 填 ws:// 地址）
     path: 2537
   philia:
     name: Philia
     type: Socket
     role: Client
     path:
       - Impl/MilkyBot
   ```
3. 先启动 `MilkyBot`，再启动 `OB11Bridge`，下游框架直接连 `ws://127.0.0.1:2537` 就能当成标准 OneBot v11 用了。

## 场景三：协议端在服务器 A，机器人在服务器 B（跨机加密转发）

不想把 QQ 协议端和大体积机器人框架挤在同一台小内存机器上时：
- **服务器 A（跑协议端 + Philia 实现端）**：实现端的 `philia` 选 `type: WebSocket`、`role: Server`、`path: "0.0.0.0:9400"`，并在 `opts.access_token` 设一个高强度密码。
- **服务器 B（跑 Yunzai 或 Philia 应用端）**：连接类型选 `WebSocket`、`role: Client`、地址填 `ws://服务器A公网IP:9400`，填上相同的 `access_token`。
