---
title: Rust 项目与 TUI 协同管理
icon: lightbulb
order: 5
category:
  - 使用指南
---

在同一工作区中同时部署 TypeScript 项目与 Rust 二进制项目（如 [`philia-rs-app-template`](https://github.com/TRSSo/philia-rs-app-template) 或自定义 `philia-rs` 应用/实现端）时，可根据运维需求选择**同工作区独立运行**或**挂载至 `plugin/` 由 `node . tui` 统一创建与启停**。

## 两端原生支持范围对比

首先明确 `TRSSo/Philia`（TypeScript）与 `TRSSo/philia-rs`（Rust）当前在目录约定与管理接口上的边界：

1. **插件工作区目录名必须为 `plugin/`（单数）**：
   - `TRSSo/Philia` 根目录的 `pnpm-workspace.yaml` 声明工作区为 `plugin/*`（不是 `plugins/`）。
   - `src/project/project/index.ts` 启动时仅扫描 `<Philia根目录>/plugin/<名称>/lib/impl.js` 与 `plugin/<名称>/lib/app.js`，并读取其导出的 `Project` 类注册到 TUI「创建项目」菜单。
   - **两端均不会自动扫描或编译裸露的 `Cargo.toml` 或二进制可执行文件**：直接将未带 JS 包装层的 Rust 工程放入 `plugin/`（或 `plugins/`）不会自动出现在 `node . tui` 的可创建类型列表中。
2. **`Project/` 实例目录天然互通**：
   - `node . tui` 主界面列表与 `philia-rs list` 均扫描 `Project/Impl/<实例名>` 和 `Project/App/<实例名>`，按 `1..N` 连续编号（自动忽略缺少 `philia` 字段的无效配置）。
3. **运行时 `Manager` 套接字差异**：
   - TypeScript 项目启动后会在 `<项目实例目录>/Manager` 监听管理 Socket（暴露 `stop`、`closeConsole`、`getLog`、`followLog`、`unfollowLog`、`countNotice`、`listNotice`、`handleNotice`），供 `node . tui` 后台守护、实时看日志与处理通知。
   - `philia-rs` 的 `philia-project::ProjectManager` 在内存中实现了日志缓冲、通知队列与 `ManagerRpcDispatcher`，但默认不自动绑定 `<项目实例目录>/Manager` 本地套接字（且在 Linux 上 TS 使用 `\0` 抽象命名空间 UDS，而 Rust 使用文件系统 UDS）；`philia-rs run` 也仅内置加载 `Milky` 与 `OneBotv11` 标准配置，自定义 Rust 插件工程编译为各自独立的可执行程序运行。

| 操作能力                            | `node . tui` / `node . run` (TS)                   | `philia-rs` CLI                     | Rust 插件二进制 (`philia-rs-app-template`) |
| ----------------------------------- | -------------------------------------------------- | ----------------------------------- | ------------------------------------------ |
| 扫描列出 `Project/{Impl,App}/*`     | 支持                                               | 支持（`philia-rs list`）            | —                                          |
| 交互式创建配置 / 生成 `config.yml`  | 支持（内置类型 + `plugin/<名>/lib/{impl,app}.js`） | —                                   | 支持（`<bin> init Project/App/<名> ...`）  |
| 校验 `config.yml`                   | 启动与创建时自动校验                               | 支持（`philia-rs check`）           | 支持（`<bin> check`）                      |
| 运行内置 `Milky` / `OneBotv11` 项目 | 支持（后台守护与前台）                             | 支持（`philia-rs run [--dry-run]`） | —                                          |
| 运行 Rust 插件二进制                | 需配合 `plugin/<名>/lib/app.js` 包装层             | —                                   | 原生支持（`<bin> run Project/App/<名>`）   |

## 方案一：共享 `Project/` 目录独立运行（零包装文件）

无需编写任何 JS 桥接代码，直接将 Rust 二进制工程克隆到 `plugin/<名称>`（或任意目录）编译，并将实例配置生成到共享的 `Project/App/<实例名>` 下：

```sh
# 1. 在 Philia 根目录下克隆并编译 Rust 应用端模板
git clone https://github.com/TRSSo/philia-rs-app-template plugin/rust-template
cargo build --release --manifest-path plugin/rust-template/Cargo.toml

# 2. 在共享的 Project/App/RustBot 下生成 config.yml（跨 TS/RS 推荐使用 WebSocket 或 tcp:// Socket）
./plugin/rust-template/target/release/philia-rs-app-template init Project/App/RustBot \
  --name RustTemplate \
  --rpc-type websocket \
  --role client \
  --target ws://127.0.0.1:9400

# 3. 先通过 node . tui（或 philia-rs run）启动监听 9400 端口的实现端 Server，再启动 Rust 应用端
RUST_LOG=info ./plugin/rust-template/target/release/philia-rs-app-template run Project/App/RustBot
```

在此模式下，`philia-rs list` 与 `node . tui` 均能看到 `Project/App/RustBot` 实例，但请通过对应的 Rust 二进制（或 systemd / PM2 / 容器编排）启停该实例，不要在 `node . tui` 中直接点击该纯 Rust 实例的「启动」。

## 方案二：放入 `plugin/<名称>` 并接入 `node . tui` 创建与管理

如果希望在 `node . tui` 中像原生 TypeScript 插件一样**交互式创建、后台守护启动、查看实时/归档日志（`followLog` / `Log/*.zst`）并一键优雅停止** Rust 二进制项目，可在 `plugin/<名称>/` 下补充一个轻量的 `lib/app.js`（或实现端 `lib/impl.js`）子进程托管入口。

### 1. 目录布局要求

目录必须位于 `<Philia根目录>/plugin/<项目类型名>/`，且 `config.yml` 中的 `name` 字段与该文件夹名 `<项目类型名>` 一致：

```text
Philia
├── plugin/
│   └── rust-template/                 # 插件类型名：rust-template（单数 plugin/ 目录）
│       ├── Cargo.toml                 # Rust 工程配置
│       ├── src/                       # Rust 源码
│       ├── target/release/            # cargo build -r 生成的二进制产物
│       │   └── philia-rs-app-template # （Windows 下带 .exe 后缀）
│       ├── package.json               # 声明 ESM 包（供 pnpm 工作区与 Node 导入）
│       └── lib/
│           └── app.js                 # TUI 创建与 Manager 子进程生命周期包装层
└── Project/
    └── App/
        └── RustBot/                   # 由 node . tui 创建生成的项目实例目录
            ├── config.yml
            ├── Manager                # 运行期由包装层自动托管的管理套接字
            └── Log/                   # 自动归档 Rust 子进程标准输出日志
```

### 2. `package.json` 与 `lib/app.js` 托管示例

`plugin/rust-template/package.json`：

```json
{
  "name": "philia-plugin-rust-template",
  "version": "0.0.1",
  "private": true,
  "type": "module",
  "dependencies": {
    "philia": "workspace:^"
  }
}
```

`plugin/rust-template/lib/app.js`（继承 `Common.Project`，将 Rust 子进程接入 Philia `Manager`）：

```js
import child_process from "node:child_process"
import path from "node:path"
import readline from "node:readline"
import * as inquirer from "@inquirer/prompts"
import { ulid } from "ulid"
import * as Common from "philia/project/project/common.js"
import * as Philia from "philia/project/project/philia.js"

const BIN_NAME =
  process.platform === "win32" ? "philia-rs-app-template.exe" : "philia-rs-app-template"
const BIN_PATH = path.resolve(import.meta.dirname, "..", "target", "release", BIN_NAME)

export class Project extends Common.Project {
  child = undefined

  static async createConfig(name) {
    const prefix = await inquirer.input({
      message: "请输入命令前缀:",
      default: "/",
      required: true,
    })
    const split = await inquirer.input({
      message: "请输入命令分隔符:",
      default: " ",
    })
    const philia = await Philia.Project.createConfig("Impl")
    return { id: ulid(), name, command: { prefix, split }, philia }
  }

  verifyConfig() {
    if (
      typeof this.config.command?.prefix !== "string" ||
      typeof this.config.command?.split !== "string"
    ) {
      throw new TypeError("command.prefix 与 command.split 必须为字符串")
    }
  }

  async start() {
    // node . run 启动前已自动 process.chdir 至 Project/App/<实例名>
    const child = child_process.spawn(BIN_PATH, ["run", process.cwd()], {
      cwd: process.cwd(),
      env: { ...process.env, RUST_LOG: process.env.RUST_LOG || "info" },
      stdio: ["ignore", "pipe", "pipe"],
    })
    this.child = child

    readline.createInterface({ input: child.stdout }).on("line", line => {
      if (line.trim()) this.logger.info(line)
    })
    readline.createInterface({ input: child.stderr }).on("line", line => {
      if (line.trim()) this.logger.error(line)
    })

    await new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        child.off("error", onError)
        child.off("exit", onEarlyExit)
        resolve()
      }, 600)
      const onError = err => {
        clearTimeout(timer)
        reject(err)
      }
      const onEarlyExit = (code, signal) => {
        clearTimeout(timer)
        reject(new Error(`Rust 子进程提前退出 (code=${code}, signal=${signal})`))
      }
      child.once("error", onError)
      child.once("exit", onEarlyExit)
    })
  }

  async stop() {
    const child = this.child
    this.child = undefined
    if (!child || child.exitCode !== null) return
    await new Promise(resolve => {
      const forceTimer = setTimeout(() => child.kill("SIGKILL"), 5000)
      child.once("exit", () => {
        clearTimeout(forceTimer)
        resolve()
      })
      child.kill("SIGTERM")
    })
  }
}
```

### 3. 跨语言配置与启动顺序要求

通过 `node . tui` 创建并托管混合 TS/Rust 项目时，务必遵守以下三条规则（详见 [跨语言互通与兼容性](../../dev/interop.md)）：

1. **传输协议选择 `WebSocket` 或 `tcp://` `Socket`**：
   - 在 **Linux**（TS 默认使用 `\0` 抽象套接字、Rust 使用文件系统 UDS）与 **Windows**（TS 使用 Named Pipe、Rust 不支持本地 UDS）上，跨 TS/RS 通信在 TUI 创建时请选择 **`WebSocket`**（如端口 `9400` / `ws://127.0.0.1:9400`），或在选择 **`Socket` → `自定义`** 时显式填写 `tcp://127.0.0.1:9400`。
   - 此外，由于 `Common.Project` 构造器会调用 TS 侧 `verifyPhiliaConfig()`，`philia.type` 仅允许 `Socket` 或 `WebSocket`（不可填 Rust 专有的独立 `Http`）。
2. **注意启动先后顺序（或角色分配）**：
   - Rust 侧 `Client` 角色在启动阶段要求目标 `Server` 已经处于监听状态，否则子进程会立即退出并触发上述 `onEarlyExit` 启动回滚。
   - 因此若 Rust 应用端配置为 `role: Client`，请先在 TUI 中启动实现端（`role: Server`），再启动 Rust 应用端；或者反过来将 Rust 应用端设为 `role: Server`（例如监听 `ws` 端口或 `tcp://127.0.0.1:9400`）、将 TS 实现端设为 `role: Client`（支持后台自动重连，无惧启动先后顺序）。
3. **编译更新二进制后执行依赖链接**：
   - 首次添加 `plugin/<名称>/package.json` 后，在 `Philia` 根目录执行一次 `pnpm i`；此后每次修改 Rust 源码重新 `cargo build -r` 后，直接在 `node . tui` 中停止并重新启动对应实例即可加载最新二进制。
