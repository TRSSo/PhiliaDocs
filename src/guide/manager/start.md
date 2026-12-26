---
title: 启动与停止项目
icon: lightbulb
order: 3
category:
  - 使用指南
---

## 后台运行（日常挂机）

- **在 WebUI 中**：直接在 **概览** 卡片上点 **启动** / **停止** / **重启**。
- **在终端 `node . tui` 中**：选中项目点 **启动**，项目就会转入后台独立运行——此时退出 TUI 菜单不会关掉已启动的机器人；要关掉它，重新进 `node . tui` 选中该项目点 **停止** 即可。
- **在 `philia-rs` 中**：
  ```sh
  philia-rs start Project/Impl/NapCat
  philia-rs stop Project/Impl/NapCat
  ```

## 前台运行（看实时输出排障）

如果刚配好想直接看终端报错，或者某个项目点后台启动一直起不来，可以用**前台模式**在当前窗口直接跑（按 `Ctrl+C` 停止）：

```sh
# 标准版前台启动指定项目
node . run Project/Impl/NapCat

# philia-rs 前台启动（加 --dry-run 可只测配置和启动自检）
philia-rs run Project/Impl/NapCat
```

## 常见启动失败原因速查

1. **提示端口已被占用（`EADDRINUSE`）**：
   说明该端口（如 `2536` 或 `2530`）已经被另一个未关闭的实例或其他软件占了。先在 TUI / WebUI 里确认是不是已经启动过一遍，或者去 `config.yml` 换一个没占用的端口号。
2. **Rust 客户端启动报连接失败**：
   `philia-rs`（以及 Rust 编写的插件）在作为 `role: Client` 首次启动时，要求对端的 `role: Server` 已经在运行。请**先启动设为 `Server` 的那一端（通常是实现端），再启动 `Client` 端**；一旦启动成功，后续运行中途对端重启会自动重连，不需要手动干预。
3. **配置填错无法启动**：
   不确定手动改的 `config.yml` 哪里缩进或格式写错了，可以用 `philia-rs check Project/Impl/NapCat` 或打开 WebUI 的 **配置** 页面看红色字段提示。
