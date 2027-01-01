# hello-deb

> 一个最小的 Debian 打包示例，提供 **amd64 (x64)** 与 **arm64 (aarch64)** 两种架构的 deb 包，内置 CI 自动构建验证与 Tag 自动发版。

[中文](#中文) · [English](#english)

[![Build](https://github.com/maoxian3824/hello-deb/actions/workflows/build.yml/badge.svg)](https://github.com/maoxian3824/hello-deb/actions/workflows/build.yml)
[![Release](https://img.shields.io/github/v/release/maoxian3824/hello-deb)](https://github.com/maoxian3824/hello-deb/releases/latest)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

安装后提供 `/usr/bin/hello-deb` 命令，执行即输出 `hello`。

## 中文

### 下载

所有架构的包都在同一个 Release 下，最新版可直接访问 [Releases 页面](https://github.com/maoxian3824/hello-deb/releases/latest) 下载：

| 架构 | 适用设备 | 下载（v1.1.0） |
|---|---|---|
| amd64 (x64) | 普通 PC / 服务器 | [hello-deb_1.1.0_amd64.deb](https://github.com/maoxian3824/hello-deb/releases/download/v1.1.0/hello-deb_1.1.0_amd64.deb) |
| arm64 (aarch64) | ARM 手机 / 开发板 / proot 容器 | [hello-deb_1.1.0_arm64.deb](https://github.com/maoxian3824/hello-deb/releases/download/v1.1.0/hello-deb_1.1.0_arm64.deb) |

```bash
# amd64
curl -LO https://github.com/maoxian3824/hello-deb/releases/download/v1.1.0/hello-deb_1.1.0_amd64.deb

# arm64
curl -LO https://github.com/maoxian3824/hello-deb/releases/download/v1.1.0/hello-deb_1.1.0_arm64.deb

# 校验完整性（同一 Release 下的 SHA256SUMS.txt）
curl -LO https://github.com/maoxian3824/hello-deb/releases/download/v1.1.0/SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt
```

### 安装与卸载

```bash
uname -m
# x86_64  -> 用 amd64 包
# aarch64 -> 用 arm64 包

sudo dpkg -i hello-deb_1.1.0_amd64.deb   # 或 arm64 包
hello-deb         # 输出: hello

sudo dpkg -r hello-deb                  # 卸载
```

### 在 Termux 上使用

**Termux 原生环境无法直接安装本 deb 包**：Termux 使用 Android Bionic libc 而非 glibc，且安装前缀为 `/data/data/com.termux/files/usr`，与 Debian 包体系不兼容。有两种可行方式：

#### 方式一：proot-distro（推荐，用 arm64 包）

```bash
pkg install proot-distro
proot-distro install debian
proot-distro login debian

# 进入 Debian 容器后（注意 tag 为 v1.1.0）
curl -LO https://github.com/maoxian3824/hello-deb/releases/download/v1.1.0/hello-deb_1.1.0_arm64.deb
dpkg -i hello-deb_1.1.0_arm64.deb
hello-deb   # 输出: hello
```

#### 方式二：Termux 原生（不用 deb，直接放脚本）

程序本体只是一个 POSIX shell 脚本，可直接放进 Termux 的 `$PREFIX/bin`：

```bash
curl -L https://raw.githubusercontent.com/maoxian3824/hello-deb/master/usr/bin/hello-deb -o $PREFIX/bin/hello-deb
chmod 755 $PREFIX/bin/hello-deb
hello-deb   # 输出: hello
```

### 从源码构建

需要 Debian/Ubuntu 环境（或装有 `dpkg-deb` 的 Linux 环境），构建前确保根目录 `VERSION` 文件中的版本号正确：

```bash
sh build.sh              # 构建 amd64 包（默认）
sh build.sh arm64        # 构建 arm64 包（等价于 sh build-arm64.sh）
sh build-arm64.sh        # 同上，构建 arm64 包
```

产物输出到仓库根目录：`hello-deb_<VERSION>_amd64.deb` 与 `hello-deb_<VERSION>_arm64.deb`（当前版本号为 `1.1.0`）。

- 构建脚本直接在独立 `mktemp -d` 临时目录中组装文件并在退出时自动清理，不会在工作区留下临时目录。
- 包文件统一来自仓库内的 `usr/bin/hello-deb`、`DEBIAN/control`（模板）和 `DEBIAN/postinst`，打包时只替换 `Version` 与 `Architecture` 字段。

### 包结构与仓库布局

```text
hello-deb/
├── VERSION              # 唯一版本号来源
├── DEBIAN/
│   ├── control          # 包元信息模板（打包时覆盖 Version / Architecture）
│   └── postinst         # 安装后脚本
├── usr/bin/hello-deb    # 实际安装到 /usr/bin/hello-deb 的脚本
├── build.sh             # 通用构建入口（默认 amd64，可传 arm64）
└── build-arm64.sh       # arm64 便捷入口
```

### 打包要点说明

- **架构命名**：Debian 体系里 x86_64 统一写作 `amd64`，写错会导致 64 位机器拒绝安装。
- **权限要求**：`DEBIAN/control` 必须 `644`，可执行程序与 `postinst` 必须 `755`。
- **打包命令**：使用 `dpkg-deb --build --root-owner-group` 保证包内文件属主为 `root/root`。

### 持续集成与自动发版

- 推送到 `master` / `main` 或发起 PR 时，GitHub Actions 自动构建两个架构的包并执行全部校验（架构字段、版本号、权限、文件数量、amd64 实际安装运行卸载）。
- **发布新版本只需两步**：修改根目录 `VERSION` 并更新 `CHANGELOG.md` 后，推送一个以 `v` 开头且与版本号一致的标签（例如 `VERSION` 为 `1.2.0` 时打 `v1.2.0`）。CI 会自动校验版本一致、构建验证，并把 `.deb` 和 `SHA256SUMS.txt` 上传到对应的 GitHub Release。

## English

A minimal Debian packaging example providing both **amd64 (x86_64)** and **arm64 (aarch64)** `.deb` packages. Installing it adds `/usr/bin/hello-deb`, which simply prints `hello`.

### Download

Get the latest `.deb` packages and `SHA256SUMS.txt` from [Releases](https://github.com/maoxian3824/hello-deb/releases/latest):

```bash
curl -LO https://github.com/maoxian3824/hello-deb/releases/download/v1.1.0/hello-deb_1.1.0_amd64.deb
sudo dpkg -i hello-deb_1.1.0_amd64.deb
hello-deb   # -> hello
```

### Build & Release

- Build with `sh build.sh` (amd64) or `sh build.sh arm64` / `sh build-arm64.sh`. The package version is read from the single-source `VERSION` file.
- Pushing a `v*` tag matching `VERSION` triggers GitHub Actions to build, run verification (architecture, permissions, file count, dpkg install/run/remove), and publish both `.deb` files plus `SHA256SUMS.txt` to the GitHub Release automatically.
- For **Termux**, native installation of Debian `.deb` packages is not supported (Bionic libc and different prefix). Use `proot-distro` with Debian inside and install the arm64 package, or place `usr/bin/hello-deb` directly into `$PREFIX/bin` as shown above.

## License

MIT
