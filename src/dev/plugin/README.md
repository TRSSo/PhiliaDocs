---
dir: { order: 9 }
title: 应用端插件
icon: code
order: 1
category:
  - 开发指南
  - 应用协议
  - 应用端
  - 插件
---

为简化 TypeScript 应用端业务开发，Philia 内置了完整的应用端插件框架（位于 `src/plugin/`），支持函数式定义与类装饰风格两种写法。

## 快速开始

可通过官方插件模板仓库初始化开发环境：

```sh
git clone -b dev --single-branch https://github.com/TRSSo/Philia-App-Template plugin/template
cd plugin/template
pnpm i
pnpm build
```

应用端项目的 `config.yml` 中需包含命令前缀与参数分隔符配置：

```yaml
command:
  prefix: "/"
  split: " "
```

## 定义插件

### 函数式插件（`createPlugin`）

插件按 `priority` 数值从小到大排序执行（数值越小优先级越高，默认为 `0`）：

```ts
import { createPlugin } from "philia"

export default createPlugin({
  name: "example",
  desc: "示例插件",
  priority: 100,

  // 1. 命令组：支持单命令字符串、多别名字符串数组、或正则表达式 RegExp
  command: [
    {
      cmd: "echo",
      async method(ctx, args) {
        await ctx.reply(`收到参数：${args}`)
      },
    },
    {
      cmd: ["ping", "status"],
      async method(ctx, cmd, args) {
        await ctx.reply(`命中命令 ${cmd}，附加参数：${args}`)
      },
    },
    {
      cmd: /^roll\s+(\d+)$/,
      scene: "group",
      async method(ctx, match) {
        const max = Number(match[1]) || 100
        await ctx.reply(`掷出点数：${Math.floor(Math.random() * max) + 1}`)
      },
    },
  ],

  // 2. 中间件组：调用 next() 放行后续链条，不调用则直接短路拦截
  middleware: [
    {
      type: "message",
      async method(ctx, next) {
        ctx.logger.debug("收到消息：", ctx.event.summary)
        return next()
      },
    },
  ],

  // 3. 事件监听组：监听 message / notice / request 事件
  event: [
    {
      type: "notice",
      scene: "group_member_add",
      async method(ctx) {
        await ctx.reply(`欢迎 ${ctx.event.user.name} 加入本群`)
      },
    },
  ],

  // 4. 定时任务组：基于 node-schedule 规则，插件停止时自动取消所有任务
  schedule: [
    {
      spec: "0 0 * * *",
      async method(globalCtx) {
        globalCtx.logger.info(`当前已连接实现端数量：${globalCtx.ctx_map.size}`)
      },
    },
  ],

  // 5. 生命周期回调
  start(globalCtx) {
    globalCtx.logger.info("插件已加载")
  },
  stop(globalCtx) {
    globalCtx.logger.info("插件已卸载")
  },
  connect(baseCtx) {
    baseCtx.logger.info("机器人已上线：", baseCtx.self.name)
  },
  close(baseCtx) {
    baseCtx.logger.info("机器人连接已断开：", baseCtx.self.name)
  },
})
```

### 类风格插件（继承 `Plugin`）

对于需要按事件封装独立实例状态的复杂交互，可继承 `Plugin` 基类（每次触发方法时自动实例化并注入 `this.ctx`）：

```ts
import { Plugin, type Event } from "philia"

export default class GreetingPlugin extends Plugin<Event.GroupMessage> {
  static plugin = new GreetingPlugin({
    name: "greeting-class",
    desc: "类插件示例",
    type: "message",
    scene: "group",
    command: { cmd: "hello", method: "sayHello" },
  })

  async sayHello(args: string) {
    await this.reply(`你好，${this.event.user.card || this.event.user.name}！${args}`)
  }
}
```

## 上下文 `Context` 与会话钩子（`hook`）

在命令、中间件与事件处理函数中传入的 `ctx`（`Context`）提供以下属性与便捷方法：

| 属性 / 方法                            | 说明                                                                                                                                                 |
| -------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ctx.event`                            | 当前触发的协议事件对象                                                                                                                               |
| `ctx.self`                             | 当前连接实现端的机器人自身信息（`Contact.Self`）                                                                                                     |
| `ctx.api`                              | 强类型协议 API 调用代理（如 `ctx.api.getGroupInfo({ id })`）                                                                                         |
| `ctx.logger`                           | 带机器人 ID 与插件名作用域的日志记录器                                                                                                               |
| `ctx.reply(msg)`                       | 快速回复当前会话：群事件自动发往该群，私聊事件以及 `group_invite`（邀请加群请求）自动私聊发给发起人                                                  |
| `ctx.request(result, reason?, block?)` | 快速审批当前请求事件（非 `request` 事件调用会抛出错误）                                                                                              |
| `ctx.hook.set(fn, opts?)`              | 注册持续会话钩子，默认匹配相同 `type`、`scene`、`uid`（及群聊 `gid`），回调可通过第二个参数 `cancel()` 主动注销；返回 `false` 时继续向后执行常规插件 |
| `ctx.hook.once(fn, opts?)`             | 注册一次性会话钩子，命中一次后自动移除                                                                                                               |
| `ctx.hook.promise(opts?)`              | 返回 `Promise<Context>`，在异步流程中直接 `await` 该用户的下一条消息或指定事件                                                                       |

## 命令匹配细节

应用端在匹配命令时会将消息事件中所有 `type === "text"` 的文本段拼接成一个字符串并检查是否以 `command.prefix` 开头：

- 单命令（`cmd: string`）与多命令（`cmd: string[]`）匹配前缀加 `cmd + command.split`，并将分隔符之后的剩余文本作为 `args` 传入。
- 正则命令（`cmd: RegExp`）对去除 `command.prefix` 后的文本执行正则匹配，并将 `RegExpMatchArray` 传入处理函数。
