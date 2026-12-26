---
dir: { order: 5 }
title: 通信协议
icon: code
order: 1
category:
  - 开发指南
  - 通信协议
---

## 元信息

客户端/服务端连接建立后交换的首条连接元信息。

::: tabs

@tab 定义

| 参数名  | 类型     | 描述                      |
| ------- | -------- | ------------------------- |
| id      | string   | 端唯一标识符（推荐 ULID） |
| name    | string   | 端名称                    |
| version | number   | 端版本号                  |
| encode  | string[] | 支持的编码格式数组        |
| verify  | string[] | 支持的校验/压缩格式数组   |

@tab 示例

```js
{
  id: "01JSRN5WPSWXW7P6EHP8Q65FGB",
  name: "Client",
  version: 1,
  encode: ["MsgPack", "V8Serializer", "JSON"],
  verify: ["None", "CRC32", "MD5", "SHA256", "SHA3-512", "ZSTD", "GZIP"]
}
```

:::

## 编码格式

编码格式数组按优先级从高到低排序。

标准规定必须支持的编码格式为：[JSON](https://json.org) 和 [MsgPack](https://msgpack.org)，并优先使用 `MsgPack`。

各官方实现支持的编码格式（按默认优先级排序）：

| 实现                         | 支持的编码格式                    |
| ---------------------------- | --------------------------------- |
| TypeScript（`TRSSo/Philia`） | `MsgPack`、`V8Serializer`、`JSON` |
| Rust（`TRSSo/philia-rs`）    | `MsgPack`、`JSON`                 |

::: info
当 TypeScript 端与 Rust 端互联时，协商结果会自动选中双方最高优先级的公共编码 `MsgPack`（按具名字段 Map 序列化）。跨 TS/RS 传输文件或头像等二进制内容时，规范格式为 `base64://<Base64字符串>`（同时两端均内置了原始 `MsgPack` 二进制帧、`Uint8Array` 与 JSON `Buffer` 对象的自动桥接，详见 [跨语言互通与兼容性](../interop.md)）。
:::

## 校验格式

标准规定必须支持的校验格式为：`None` 和 `CRC32`。

- `None` 表示不附加额外校验头；若底层传输已具备帧完整性保护或位于可信本机通道，可优先使用 `None`，否则使用 `CRC32`。
- 校验摘要直接拼接在编码负载字节之前：`CRC32` 使用 4 字节大端无符号整数（`UInt32BE`，IEEE 多项式），`MD5`（16 字节）、`SHA256`（32 字节）、`SHA3-512`（64 字节）均使用原始二进制字节而非十六进制字符串。

TypeScript 与 Rust 实现均支持以下校验格式：

`None` `CRC32` `MD5` `SHA256` `SHA3-512`

## 压缩格式

由于压缩帧格式自身带有完整性校验，压缩算法统一列在 `verify` 数组中参与协商。

- 本地进程间通信（`compress: false`）默认将轻量校验（`None` / `CRC32`）排在前面，压缩算法排在末尾作为兜底能力。
- 远程网络通信（如 WebSocket，默认 `compress: true`）将 `ZSTD`、`GZIP` 置于 `verify` 数组首位以优先协商压缩。

标准不强制要求支持压缩，TypeScript 与 Rust 实现均内置支持：[ZSTD](https://zstd.net) 与 [GZIP](https://gzip.org)。

## 通信格式协商

1. 客户端与服务端底层连接建立后，双向发送与接收的第一条消息均为元信息。

::: important
元信息帧固定使用 `JSON` 编码 + `CRC32` 校验（4 字节 `UInt32BE` CRC32 头 + UTF-8 JSON 字节）。
:::

2. 收到对端元信息后，首先校验协议 `version` 是否一致，随后分别计算**发送方向**与**接收方向**的格式：

3. **发送格式（本地 → 远端）**：按本地 `local` 列表顺序查找第一个远端 `remote` 也支持的项：

```js
send_encode = local.encode.find(i => remote.encode.includes(i))
send_verify = local.verify.find(i => remote.verify.includes(i))
```

4. **接收格式（远端 → 本地）**：按远端 `remote` 列表顺序查找第一个本地 `local` 也支持的项：

```js
recv_encode = remote.encode.find(i => local.encode.includes(i))
recv_verify = remote.verify.find(i => local.verify.includes(i))
```

::: tip 非对称方向协商
由于发送方向以 `local` 优先级为准、接收方向以 `remote` 优先级为准，当一端配置 `compress: true` 而另一端保持 `compress: false` 时，两个方向可能合法协商出不同的 `verify` 方式（例如一侧发送 `ZSTD`，另一侧发送 `None`）。实现通信层时必须为 `encode` 与 `decode` 分别保存独立的编解码与校验/压缩器。
:::

5. 若出现以下任一情况，判定握手失败并立即关闭连接：

- 连接建立后 5 秒（`send`）内未收到完整元信息
- 元信息 CRC32 校验不通过、JSON 解码失败或 `version` 不匹配
- 任一方向不存在双方共同支持的编码或校验格式

## 鉴权、`boot_id` 与 HTTP 事件流（SSE）

- **`access_token` 鉴权**：`Socket` 与 `WebSocket` 传输层支持在握手/连接配置中携带 `access_token`（如 HTTP/WS `Authorization: Bearer <token>` 或握手元数据字段），用于保护非回环网络接口。
- **`boot_id` 会话识别**：连接元信息可附带本次进程启动生成的随机 `boot_id`，便于对端区分“网络闪断重连”与“进程重启”，避免错误复用旧状态或序号游标。
- **HTTP `GET /events`（SSE）**：HTTP 传输支持通过 `GET /events`（`text/event-stream`）订阅服务端推送的实时事件流，并配合 `Last-Event-ID` 或事件 `seq` 进行断线续传。

<Catalog />
