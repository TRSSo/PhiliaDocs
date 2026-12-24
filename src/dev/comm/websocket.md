---
title: WebSocket 协议
icon: code
order: 3
category:
  - 开发指南
  - 通信协议
---

WebSocket 协议适用于跨主机穿透、反向代理转发、跨 TypeScript/Rust 运行时直连，以及浏览器/受限运行环境等无法直接使用本地原生 Socket 的场景。

## 帧封装与格式协商

- **二进制消息帧**：WebSocket 本身已提供完整的消息边界，因此每个二进制 WebSocket Message 直接承载编码并添加校验/压缩头后的 `Encoder` 数据包，**不再额外添加** Socket 协议中的 4 字节 `UInt32BE` 长度前缀（Rust 端接收时亦兼容 Text 帧解码，发送统一使用 Binary 帧）。
- **握手与压缩**：连接建立（`open`）后双向交换的第一条二进制消息同样为 `JSON + CRC32` 编码的[元信息](./README.md#元信息)；握手期间若提前到达后续业务消息，会先暂存并在握手完成后按序排空处理。由于 WebSocket 多用于跨网络通信，两端均默认开启压缩优先策略（`compress: true`，优先协商 `ZSTD` / `GZIP`）。

## 服务端接入模式

- **TypeScript（`TRSSo/Philia`）**：基于 `ws` 库支持三种服务端挂载模式：
  1. **独立端口监听**：直接传入监听端口号（如 `9400`）或监听配置，自动创建底层 HTTP + WebSocket 服务（默认监听所有网卡）。
  2. **复用已有 HTTP Server / `WebSocketServer`**：在已有的 HTTP 服务上挂载 WebSocket 处理，保留原有的普通 HTTP 请求监听器不受影响。
  3. **无服务器手动升级模式（`noServer`）**：在外部网关或自定义路由完成鉴权后，手动将 `upgrade` 请求转交给 Philia WebSocket 服务端完成握手。
- **Rust（`TRSSo/philia-rs`）**：`WsServer::listen(addr)` 基于 `tokio::net::TcpListener` + `tokio-tungstenite` 独立监听指定地址；通过 `PhiliaRpcHost` 读取 `config.yml` 中的纯数字端口号时默认绑定本机环回地址 `127.0.0.1:<port>`（自定义代码调用 `WsServer::listen("0.0.0.0:9400")` 可绑定全网卡）。

## 连接关闭与自动重连

- **升级中断保护**：当服务端正在关闭（`close()`）时，尚处于 HTTP `upgrade` 握手阶段或元信息交换阶段的连接会被立即中止并销毁底层 Socket，防止关闭后残留悬空会话。
- **客户端重连**：开启自动重连的客户端在非主动调用 `close()` 导致连接断开时会按线性退避重连；重连成功后重新执行元信息协商，旧会话中未完成的调用按 [`RPC_DISCONNECTED`](../call.md#断线与重连) 结算。
