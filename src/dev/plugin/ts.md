---
title: TypeScript 插件开发
icon: code
order: 2
category:
  - 开发指南
  - 应用协议
  - 应用端插件
---

为简化 TypeScript 应用端业务开发，Philia 内置了完整的应用端插件框架（位于 `src/plugin/`，通过 `"philia/plugin"` 导出 `App`、`createPlugin`、`Plugin` 与 `type`），支持函数式链式构建器（`createPlugin`）与面向对象类插件（`Plugin`）两种写法。

## 快速开始与官方模板

可通过官方模板仓库 [`TRSSo/Philia-App-Template`](https://github.com/TRSSo/Philia-App-Template) 在 `<Philia>/plugin/` 工作区目录（`pnpm-workspace.yaml` 默认关联 `plugin/*`，运行时同时扫描 `plugin/` 与 `plugins/`，也可通过 `node . tui` → `📦 插件管理` 一键克隆或新建脚手架）下初始化插件工程：

```sh
git clone https://github.com/TRSSo/Philia-App-Template plugin/template
pnpm i
pnpm --dir plugin/template run build
pnpm --dir plugin/template test
```

::: tip

- 如需参考包含跨平台子进程守护、自动部署、动态配置 Schema（`when` 条件展示）与多账号协议桥接的完整 TypeScript 生产级应用插件实现，可参阅官方仓库 [`TRSSo/Philia-App-Yunzai`](https://github.com/TRSSo/Philia-App-Yunzai)。
- 如需在 `<Philia>/plugin/` 下放置 Rust 二进制项目并通过 `node . tui` 与 TypeScript 插件项目协同创建和管理，请参阅 [Rust 项目与 TUI 协同管理](../../guide/manager/rust-tui.md)。
  :::

模板仓库目录结构如下：

```text
Philia-App-Template
├── src/
│   ├── index.ts               # 包根导出入口（导出 Project 与内置示例插件）
│   ├── app.ts                 # 应用端项目入口（继承 App.Project，加载 app/ 目录）
│   └── app/                   # 插件目录（启动时自动扫描顶层编译后的 .js 文件）
│       ├── middleware.ts      # 消息中间件：高优先级空消息过滤、耗时统计与短路拦截
│       ├── repeater.ts        # 复读机：单次 Promise 钩子与持续会话钩子
│       ├── command.ts         # 命令示例：单命令、多别名命令、正则命令与群聊限定命令
│       ├── class-plugin.ts    # 类插件示例：继承 Plugin 基类与按事件实例化上下文
│       └── event-notice.ts    # 事件与生命周期：群通知、请求监听、定时任务与启停回调
└── test/
    └── template.test.js       # 单元测试与 WebSocket RPC 端到端集成测试
```

应用端入口 `src/app.ts` 继承 `App.Project` 并指定插件扫描目录（支持传入单个目录字符串或目录字符串数组），Philia 项目管理器会自动识别 `plugin/<名称>/lib/app.js` 导出的 `Project`：

```ts
import path from "node:path"
import { App } from "philia/plugin"

export class Project extends App.Project {
  constructor(config: App.IConfig) {
    super(config, path.join(import.meta.dirname, "app"))
  }
}
```

应用端项目的 `config.yml` 中需包含 `command.prefix` 与 `command.split` 字符串配置：

```yaml
id: 01JSRP00000000000000000001
name: template
command:
  prefix: "/"
  split: " "
philia:
  name: Philia
  type: Socket
  role: Client
  path:
    - Impl/NapCat # 工作区已有项目简写（TS 与 Rust 双端通用；亦支持相对路径 ../../Impl/NapCat/Philia、file://、unix://、tcp:// 或 WebSocket）
```

::: tip 跨语言回复格式说明
`ctx.reply(data)` 会将 `data` 透传给 `api.sendMsg`。TypeScript 与 Rust（`philia-rs`）实现端均支持纯文本字符串简写（如 `ctx.reply("你好")`）、单个消息段对象以及标准消息段数组 `[{ type: "text", data: "你好" }]`（详见 [跨语言互通与兼容性](../interop.md#应用协议字段兼容性与自动规范化)）。
:::

## 模板内置示例插件一览

| 文件              | 插件名称         | 优先级 | 触发方式 / 事件                                                                    | 功能说明                                                                                                                                 |
| ----------------- | ---------------- | ------ | ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `middleware.ts`   | `消息中间件`     | `-100` | `message` 中间件                                                                   | 过滤空消息段、短路拦截 `/blocked`，并统计下游处理耗时                                                                                    |
| `repeater.ts`     | `复读机`         | `0`    | `/复读 [内容]`、`/复读模式`                                                        | 无参数时通过 `ctx.hook.promise()` 等待下一条消息（支持发送“取消”中止）；`/复读模式` 通过 `ctx.hook.set()` 持续复读直至发送“退出”或“取消” |
| `command.ts`      | `命令示例`       | `0`    | `/echo <内容>`、`/ping `、`/status `、`/roll [面数]`、`/群信息`                    | 演示字符串命令、多别名数组命令、正则可选参数命令与 `scene: "group"` 场景限定                                                             |
| `class-plugin.ts` | `群问候`         | `0`    | 群聊 `/你好 [昵称]`                                                                | 演示继承 `Plugin<Philia.Event.GroupMessage>` 的类风格插件                                                                                |
| `event-notice.ts` | `事件与生命周期` | `0`    | `group_member_add`、`group_poke`、`user_poke`、`user_add`、`group_add`、`schedule` | 演示入群欢迎、戳一戳回应、好友/加群请求监听、每日定时任务与 `start`/`stop`/`connect`/`close` 回调                                        |

## 定义插件与执行管线

插件加载器会导入插件目录下所有顶层 `.js` 模块，并自动注册每个携带 `.plugin` 对象属性的导出项，按 `priority` 数值**从小到大**排序执行（数值越小优先级越高，默认为 `0`）。

单条事件到达后的派发顺序为：**会话钩子（`hook`） → 中间件链（`middleware`，禁止对同一层重复调用 `next()`） → 命令匹配（仅 `type === "message"`） → 事件处理器（`event`，首个匹配处理后即终止）**。

### 函数式插件（`createPlugin`）

通过 `new createPlugin(name, desc, priority?)` 链式注册命令、中间件、事件、定时任务与生命周期方法：

```ts
import { createPlugin } from "philia/plugin"
import type * as Philia from "philia/protocol/type"

export const example = new createPlugin("命令与事件示例", "演示函数式插件能力", 0)
  // 1. 单命令字符串、多别名字符串数组与正则表达式命令
  .command("echo", async (ctx, args) => {
    await ctx.reply(args || "用法: /echo <内容>")
  })
  .command(["ping", "status"], async (ctx, cmd, args) => {
    const suffix = args ? `: ${args}` : ""
    await ctx.reply(`pong (${cmd})${suffix}`)
  })
  .command<Philia.Event.GroupMessage>(
    /^roll(?:\s+(\d+))?$/i,
    async (ctx, match) => {
      const sides = Math.min(1000, Math.max(2, Number(match[1]) || 6))
      await ctx.reply(`掷出了 ${Math.floor(Math.random() * sides) + 1} (1-${sides})`)
    },
    { scene: "group" },
  )
  // 2. 中间件：调用 next() 放行后续链条，不调用则直接短路拦截（opts 默认 { type: "message" }）
  .middleware(async (ctx, next) => {
    const start = Date.now()
    const handled = await next()
    ctx.logger.debug(ctx.event.id, `handled=${handled}`, `${Date.now() - start}ms`)
    return handled
  })
  // 3. 事件监听：监听 notice / request / message 事件
  .event<Philia.Event.GroupMember>({ type: "notice", scene: "group_member_add" }, async ctx => {
    await ctx.reply(`欢迎 ${ctx.event.user.name} 加入 ${ctx.event.group.name}！`)
  })
  // 4. 定时任务：基于 node-schedule 规则，应用端停止时自动取消所有任务
  .schedule("0 0 0 * * *", ctx => {
    ctx.logger.info("当前已连接实现端数量:", ctx.ctx_map.size)
  })
  // 5. 生命周期回调
  .start(ctx => ctx.logger.info("插件已启动"))
  .stop(ctx => ctx.logger.info("插件正在关闭"))
  .connect(ctx => ctx.logger.info("机器人已连接:", ctx.self.name))
  .close(ctx => ctx.logger.info("机器人已断开:", ctx.self.name))
```

### 类风格插件（继承 `Plugin`）

对于需要按事件封装独立实例状态的交互，可继承 `Plugin` 基类并通过静态方法 `this.createPlugin(...)` 声明元数据（每次命中时自动实例化并注入 `this.ctx`、`this.e` 与 `this.logger`）：

```ts
import { Plugin } from "philia/plugin"
import type * as Philia from "philia/protocol/type"

export class GreetingPlugin extends Plugin<Philia.Event.GroupMessage> {
  static plugin = this.createPlugin({
    name: "群问候",
    desc: "在群聊中发送 /你好 [昵称] 获得问候。",
    type: "message",
    scene: "group",
    command: { cmd: /^你好(?:\s+(.*))?$/, method: "greet" },
  })

  async greet(match: RegExpMatchArray) {
    const target = match[1]?.trim() || this.e.user.card || this.e.user.name
    await this.reply(`你好，${target}！欢迎在 ${this.e.group.name} 交流。`)
  }
}
```

::: info 类插件生命周期中的 `this.e` 与 `this.ctx`
在 `command`、`middleware` 与 `event` 方法中，`this.ctx` 为完整事件 `Context`，`this.e` 为触发事件对象；而在 `connect` / `close` 中 `this.ctx` 为 `BaseContext`（可访问 `this.ctx.self` 与 `this.ctx.api`，`this.e` 为 `undefined`），在 `start` / `stop` / `schedule` 中 `this.ctx` 为 `GlobalContext`（可访问 `this.logger` 与 `(this.ctx as unknown as GlobalContext).ctx_map`，`this.e` 同样为 `undefined`）。
:::

## 上下文 `Context` 与会话钩子（`hook`）

在命令、中间件与事件处理函数中传入的 `ctx`（`Context`）提供以下属性与便捷方法：

| 属性 / 方法                            | 说明                                                                                                                                                                     |
| -------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `ctx.event`                            | 当前触发的协议事件对象                                                                                                                                                   |
| `ctx.self`                             | 当前连接实现端的机器人自身信息（`Contact.Self`）                                                                                                                         |
| `ctx.api`                              | 强类型协议 API 调用代理（如 `ctx.api.getGroupInfo({ id })`）                                                                                                             |
| `ctx.logger`                           | 带机器人 ID 与插件名作用域的日志记录器                                                                                                                                   |
| `ctx.reply(msg)`                       | 快速回复当前会话：群事件自动发往该群，私聊事件以及 `group_invite`（邀请加群请求）自动私聊发给发起人                                                                      |
| `ctx.request(result, reason?, block?)` | 快速审批当前请求事件（非 `request` 事件调用会抛出错误）                                                                                                                  |
| `ctx.hook.set(fn, opts?)`              | 注册持续会话钩子，默认匹配相同 `type`、`scene`、`uid`（及群聊 `gid`），回调可通过第二个参数 `cancel()` 主动注销；默认拦截事件，仅显式返回 `false` 时继续向后执行常规插件 |
| `ctx.hook.once(fn, opts?)`             | 注册一次性会话钩子，命中一次后自动移除（显式返回 `false` 时放行后续插件）                                                                                                |
| `ctx.hook.promise(opts?)`              | 返回 `Promise<Context>`，在异步流程中直接 `await` 该用户在当前会话的下一条消息或指定事件                                                                                 |

会话钩子典型用法（来自模板 `src/app/repeater.ts`）：

```ts
import { createPlugin } from "philia/plugin"

export const repeater = new createPlugin("复读机", "单次与持续复读示例")
  .command(/^复读(?:\s+([\s\S]*))?$/, async (ctx, match) => {
    let args = match[1]?.trim() ?? ""
    if (!args) {
      await ctx.reply("请发送要复读的内容，发送“取消”可结束。")
      const next = await ctx.hook.promise()
      args = next.event.summary.trim()
      if (args === "取消") {
        await next.reply("已取消复读。")
        return
      }
      await next.reply(args)
      return
    }
    await ctx.reply(args)
  })
  .command(/^复读模式$/, async ctx => {
    await ctx.reply("已进入复读模式，发送“退出”或“取消”结束。")
    ctx.hook.set(async (nextCtx, cancel) => {
      const text = nextCtx.event.summary.trim()
      if (text === "退出" || text === "取消") {
        cancel()
        await nextCtx.reply("已退出复读模式。")
        return
      }
      await nextCtx.reply(text)
    })
  })
```

## 命令匹配细节

应用端在匹配命令时会将消息事件中所有 `type === "text"` 的文本段拼接成一个字符串并检查是否以 `command.prefix` 开头：

- **单命令（`cmd: string`）与多命令（`cmd: string[]`）**：匹配去除前缀后的 `${cmd}${command.split}`（当 `command.split` 为 `" "` 时需包含命令后的空格分隔符，例如 `/echo 你好`），并将分隔符之后的剩余文本作为 `args` 传入。
- **正则命令（`cmd: RegExp`）**：对去除 `command.prefix` 后的文本执行正则匹配，并将 `RegExpMatchArray` 传入处理函数。对于允许无参数直接触发的命令（如 `/复读`、`/roll`、`/群信息`），推荐使用正则表达式命令。

## 构建、测试与自动发布分支

在插件目录（或通过 `pnpm --dir plugin/<名称>`）可执行以下脚本：

- `pnpm lint`：使用宿主 Biome 规则格式化并检查源码。
- `pnpm compile`：清理 `lib/` 并运行 `tsc` 编译。
- `pnpm minify`：使用 `@trss/minify` 压缩构建产物。
- `pnpm build`：依次执行 `lint` → `compile` → `minify`。
- `pnpm test`：基于 `node:test` 运行插件单元测试与双向 WebSocket RPC 端到端测试。

官方模板内置两套 GitHub Actions 工作流：推送到 `main` 分支后会自动运行测试并将精简运行产物发布至 `lib` 分支，同时使用 TypeDoc 生成 API 文档并自动部署至 GitHub Pages。

## 插件清单 `philia.yml` 与配置 Schema（Draft 2020-12）

为了让 `node . tui`、`philia-rs tui` 与 `Philia-WebUI` 能够在未启动项目进程时统一发现插件并自动渲染交互式创建向导与可视化配置表单，插件仓库根目录应提供 `philia.yml` 清单，内嵌符合 **JSON Schema Draft 2020-12** 标准的 `schema` 字段及 `x-philia` UI 扩展元数据：

```yaml
# yaml-language-server: $schema=https://p.trss.me/schema/philia-manifest.schema.json
name: philia-template
runtime: typescript # Rust 插件填 rust 并提供 bin 字段
type: app # app（应用端）或 impl（实现端）
role: app
entry: ./lib/app.js
desc: 应用端插件模板
schema:
  $schema: https://json-schema.org/draft/2020-12/schema
  type: object
  title: 应用插件配置
  required: [id, name, command, philia]
  properties:
    id:
      type: string
      minLength: 1
      x-philia:
        title: 项目实例 ID
        autoGenerate: ulid
        readonly: true
        widget: hidden
        order: 1
    command:
      type: object
      required: [prefix, split]
      properties:
        prefix:
          type: string
          default: "/"
          x-philia:
            title: 命令前缀
            prompt: "请输入命令前缀:"
            widget: text
            group: 命令插件配置
            order: 10
```

### 动态导出与同步校验（`export-schema`）

- **编辑器自动补全与校验**：在 `philia.yml` 首行添加 `# yaml-language-server: $schema=https://p.trss.me/schema/philia-manifest.schema.json` 即可获得 IDE 实时校验（`x-philia` 扩展字段定义见 `https://p.trss.me/schema/philia-x-ext.schema.json`）。
- **TypeScript 插件（`Project.getConfigSchema()`）**：在 `src/app.ts` 中使用 `"philia/project/schema"` 提供的构建器（`createCommandConfigSchema`、`createPhiliaRpcSchema`、`createLoggerConfigSchema`、`toPlainJsonSchema`）实现 `static override getConfigSchema()` 与 `static override createConfig()`，并通过 `pnpm run export-schema`（如模板内置的 `scripts/export-schema.mjs --sync` / `--check`）自动生成或校验 `philia.yml`，保证代码类型与静态清单严格一致。
- **Rust 插件（`ConfigSchemaProvider`）**：在 `philia-rs-app-template` 中为配置结构体实现 `philia_project::ConfigSchemaProvider` 特征，并调用内置 CLI 子命令 `<binary> export-schema --manifest --sync` 同步更新 `philia.yml`。
- **常用 `x-philia` 扩展字段**：支持 `widget`（`text`、`password`、`port`、`select`、`multiselect`、`tags`、`switch`、`hidden`、`object-list`、`kv-map`）、`group`、`order`、`prompt`、`secret: true`（WebUI 自动脱敏回填）、`autoGenerate: "ulid"`、`skipInWizard: true`、`actions`（如 `{ id, label, kind: "probe", targetField }`）以及按兄弟字段动态切换子表单的 `variants` 条件分支。

## 子插件策略持久化、上下文 KV 与单元测试底座

- **子插件运行策略（`<projectDir>/data/plugins.yml`）**：`PluginManager` 自动将各子插件的 `enabled`、`enable_groups`、`disable_groups`（黑名单优先于白名单）及独立 `config` 原子持久化至实例目录下的 `data/plugins.yml`，重启与 `reloadSubPlugins()` 后自动恢复。
- **上下文资源与热重载清理（`ctx.dataDir` / `ctx.kv` / `ctx.signal` / `ctx.onDispose`）**：
  - `ctx.dataDir`：子插件专属持久化目录（名称自动做路径安全转义）。
  - `ctx.kv`：基于原子写入的轻量异步键值存储（`await ctx.kv.get(key)` / `set(key, val)` / `delete(key)`）。
  - `ctx.signal` 与 `ctx.onDispose(fn)`：在子插件被停用或热重载时自动触发 `AbortSignal` 并执行注册的清理回调，防止原生定时器或外部连接泄漏。
- **命令权限分级强校验（`PermissionLevel`）**：在 `command` 定义上声明 `permission: PermissionLevel.Admin`（或 `Owner` / `User` / `Ban`）后，`EventHandle.command()` 会根据 `App` 配置的 `permission.owners` / `admins` / `banned` 及群聊管理员身份自动拦截越权调用。
- **零套接字单测底座（`philia/testing`）**：
  ```ts
  import { createTestHost } from "philia/testing"
  import myPlugin from "../src/app/my-plugin.js"

  const host = await createTestHost(myPlugin.plugin, { owners: ["10001"] })
  await host.sendMessage("/admin-cmd", { userId: "10001", groupId: "90001" })
  console.log(host.sentMessages)
  await host.cleanup()
  ```

## WebUI 控制台扩展接口与 Schema 控件协议参考

`Philia-WebUI` 在读取插件 `philia.yml` 渲染配置工作台及对外提供自动化运维接口时遵循以下契约：

- **深层结构化表单控件**：
  - `type: "array"` 且 `items` 为对象 Schema（或显式指定 `x-philia.widget: "object-list"`）：渲染为可折叠对象卡片列表（新增自动填充默认值、复制时自动清空 `SECRET_MASK` 敏感掩码字段、支持上下排序与删除）。
  - `type: "object"` 且无固定 `properties`、包含 `additionalProperties` Schema（或指定 `x-philia.widget: "kv-map"`）：渲染为动态键值字典编辑器（含键名唯一性校验与 RFC 6901 JSON Pointer 转义）。
  - `x-philia.actions`：声明 `{ id, label, kind: "probe", targetField }` 时在字段旁渲染在线探测按钮，由服务端 `POST /api/v1/projects/:kind/:name/config/probe` 在 SSRF 防护校验后执行 HTTP/WS 连通性测试。
  - 包含递归 `$ref` 或对象 `oneOf` 联合等无法静态展开的结构时，界面显示提示徽章并提供一键跳转至保留注释的 YAML AST 编辑器。
- **控制台核心 REST API 与 RBAC 约定**：
  - 会话鉴权与角色：`GET /api/v1/auth/status` 返回 `{ authenticated, role: "admin" | "viewer" }`；管理员可通过 `GET / POST /api/v1/auth/viewer-token` 在线查询、热开启/轮换或关闭 `viewer_token`（自动吊销在线 `viewer` 会话），`viewer` 会话仅允许读取状态、拓扑与脱敏配置，所有写接口以及 `/api/v1/settings`、`/api/v1/workspace/backup`、`/api/v1/audit` 均由 `requireAdmin` 拦截返回 `403`。
  - 变更审计与时序指标：所有管理员变更请求追加记录至 `audit.jsonl`（5 MB 自动轮转，通过 `GET /api/v1/audit` 查询）；运行中项目按 10 秒间隔维护 360 点（1 小时）环形指标缓冲，通过 `GET /api/v1/projects/:kind/:name/metrics/history?window=15m|1h` 获取。
  - 插件生命周期接口：`POST /api/v1/plugins/:name/check-update`（对比远端分支最新提交与本地脏状态）、`POST /api/v1/plugins/:name/update-git`（支持干净工作区下的 `resetToRemote` 强推分支恢复与源码分支自动构建）、`DELETE /api/v1/plugins/:name`（带 `Project/{Impl,App}/*` 实例引用保护与 `force` 参数）。
