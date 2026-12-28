---
title: ICQQ
icon: code
order: 5
category:
  - 开发指南
  - 应用协议
  - 实现端
---

`TRSSo/Philia-Impl-ICQQ` 是基于 `icqq` 协议库的 Philia 官方实现端插件，将 QQ 协议事件与 API 映射为标准 Philia [通信协议](../comm/)与[应用协议](../proto/)。

## 安装

在 Philia 工作区目录下克隆预编译 `lib` 分支并安装依赖：

```sh
git clone --depth 1 -b lib https://github.com/TRSSo/Philia-Impl-ICQQ plugin/Philia-Impl-ICQQ
pnpm i -P
```

也可以在 `Philia-WebUI` 的 **插件管理** 页面或 `node . tui` → **📦 插件管理** 中一键安装。

## 交互式登录（Notice）

`Philia-Impl-ICQQ` 通过 Philia 通知机制上报登录验证流程（兼容终端 TUI 与 `Philia-WebUI` 弹窗）：

- **扫码登录**：推送二维码链接与过期倒计时，支持扫码确认后自动续签会话。
- **滑块验证**：推送验证 URL 与手动提交 Ticket 的输入框。
- **设备锁 / 短信验证码**：推送验证方式选择与短信验证码回填。

## 与应用端对接

创建 `Philia-Impl-ICQQ` 实现端实例后，任意兼容 Philia 协议的应用端（如 `Philia-App-Template`、`Philia-App-Yunzai`、`Yunzai-Philia-Plugin` 或 `philia-rs` 应用）均可通过 `Socket` 或 `WebSocket` 连接并订阅事件。
