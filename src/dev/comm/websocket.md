---
title: WebSocket 协议
icon: code
order: 3
category:
  - 开发指南
  - 通信协议
---

WebSocket 协议适用于跨主机穿透、反向代理转发以及浏览器/受限运行环境等无法直接使用原生 Socket 的场景。

## 帧封装与格式协商

- **二进制消息帧**：WebSocket 本身已提供完整的消息边界，因此每个二进制 WebSocket Message 直接承载编码并添加校验/压缩头后的 `Encoder` 数据包，**不再额外添加** Socket 协议中的 4 字节 `UInt32BE` 长度前缀。
- **握手与压缩**：连接建立（`open`）后双向交换的第一条二进制消息同样为 `JSON + CRC32` 编码的[元信息](./README.md#元信息)。由于 WebSocket 多用于跨网络通信，默认开启压缩优先策略（`compress: true`，优先协商 `ZSTD` / `GZIP`）。

## 服务端接入模式

在 TypeScript（`TRSSo/Philia`）与 Rust（`TRSSo/philia-rs`）中，WebSocket 服务端支持灵活嵌入现有 HTTP 服务或独立监听端口：

1. **独立端口监听**：直接传入监听端口号（如 `9400`）或监听配置，自动创建底层 HTTP + WebSocket 服务。
2. **复用已有 HTTP Server / `WebSocketServer`**：在已有的 HTTP 服务上挂载 WebSocket 处理，保留原有的普通 HTTP 请求监听器不受影响。
3. **无服务器手动升级模式（`noServer`）**：在外部网关或自定义路由完成鉴权后，手动将 `upgrade` 请求转交给 Philia WebSocket 服务端完成握手。

## 连接关闭与自动重连

- **升级中断保护**：当服务端正在关闭（`close()`）时，尚处于 HTTP `upgrade` 握手阶段或元信息交换阶段的连接会被立即中止并销毁底层 Socket，防止关闭后残留悬空会话。
- **客户端重连**：非主动调用 `close()` 导致的连接断开会触发客户端重连机制；重连成功后重新执行元信息协商，旧会话中未完成的调用按 [`RPC_DISCONNECTED`](../call.md#断线与重连) 结算。
