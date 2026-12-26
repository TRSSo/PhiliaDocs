---
dir: { order: 4 }
title: 项目管理器
icon: lightbulb
order: 1
category:
  - 使用指南
---

## 介绍

项目管理器用于创建、启动与管理实现端及应用端项目。

- TypeScript 实现通过 `node . tui` 提供交互式终端界面（TUI），并支持 `node . run <项目路径>` 直接运行单个项目。
- Rust 实现（`philia-rs`）共享同一套 `Project/`、`plugin/` / `plugins/` 目录结构与 `config.yml` 规范，可通过 `philia-rs tui`、`philia-rs start` / `stop` / `run`、`philia-rs plugin`、`philia-rs list`、`philia-rs check` 进行管理与运行；双端 TUI 协同管理详见 [Rust 项目与 TUI 协同管理](./rust-tui.md)；图形化网页与手机 PWA 管理详见 [WebUI 可视化控制台](./webui.md)。

## 📂 项目文件夹示意图

```text
Philia
├── lib      # 运行库
├── plugin   # 扩展实现端/应用端插件目录（同时兼容扫描 plugins/）
├── Log      # 管理器日志
└── Project  # 项目实例根目录
    ├── Impl # 实现端项目
    │   ├── 项目A
    │   │   ├── config.yml # 项目配置
    │   │   ├── Data       # 运行数据
    │   │   └── Log        # 项目日志（含归档压缩日志）
    │   └── 项目B
    ├── App  # 应用端项目
    │   └── 项目C
    │       └── config.yml
    └── TTY  # 终端调试实现端数据与缓存（运行 tty 时生成）
```

::: info
可以看到所有自动创建的实例与数据文件夹都是首字母大写（或全大写），这些文件夹可以根据需要进行备份或清理，而小写源码与运行库文件夹请勿随意改动。
:::

<Catalog />
