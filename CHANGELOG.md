# Changelog

本项目的所有重要变更都记录在此文件。

格式参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，
版本号遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [1.1.0] - 2027-01-01

### 新增

- **arm64 (aarch64)** 架构构建支持（`build-arm64.sh`），与 **amd64 (x64)** 一同覆盖 PC 与 ARM 设备/开发板。
- 新增 **GitHub Actions** 工作流：自动构建并校验两个架构的包（架构字段、755 权限、文件数量、实际安装/运行/卸载端到端测试），生成 `SHA256SUMS.txt`。
- 工作流支持推送 `v*` 标签时**自动发布 GitHub Release** 并上传双架构 `.deb` 与 `SHA256SUMS.txt`，同时校验 `VERSION` 与 tag 一致。
- 新增根目录 `VERSION` 文件作为唯一版本源，脚本与 CI 自动读取。
- 补充 README 英文说明段落。

### 修复与改进

- **修复 README 中 Termux proot 安装的失效下载链接**：原文档误写为不存在的 `v1.0.0-arm64` 标签地址，统一修正到对应正式版本标签。
- **修正 CHANGELOG 版本归属**：此前将 arm64 与 CI 内容误记在 `1.0.0` 下（`v1.0.0` 原始提交实际仅含 amd64 包），现已归入 `1.1.0`。
- **消除构建脚本重复代码**：`build-arm64.sh` 统一委托给 `build.sh arm64`；构建脚本直接复用仓库内的 `usr/bin/hello-deb` 与 `DEBIAN/` 源文件，不再用内联 heredoc 重复生成。
- 统一包维护者信息为 `maoxian3824`，去除占位邮箱 `Your Name <you@example.com>`，并统一 amd64/arm64 的 `Description`。
- 打包暂存目录改为 `mktemp -d` 临时目录并在退出时自动清理，不再在工作区残留 `hello-deb/`、`hello-deb-arm64/` 目录。

## [1.0.0] - 2026-10-06

### 新增

- 首个 amd64 (x64) 打包源码与最小示例：`build.sh`、`DEBIAN/control`、`DEBIAN/postinst`、`usr/bin/hello-deb`。
- 安装后提供 `/usr/bin/hello-deb` 命令，执行输出 `hello`。

### 已知限制（当时版本）

- 原始 `v1.0.0` 标签源码仅包含 amd64 构建脚本，尚无 arm64 脚本、CI 工作流与 Termux 说明（这些能力在 1.1.0 中正式纳入版本管理并发布）。
- **Termux 原生环境无法直接安装 Debian deb 包**（Bionic libc 与前缀路径不兼容），需使用 proot-distro 容器或直接放置脚本（见 README）。

[1.1.0]: https://github.com/maoxian3824/hello-deb/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/maoxian3824/hello-deb/releases/tag/v1.0.0
