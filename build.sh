#!/bin/sh
# build.sh — 构建 hello-deb deb 包（默认 amd64，可传入 amd64 或 arm64）
# 用法: sh build.sh [amd64|arm64]
# 版本号读取自根目录 VERSION 文件，产物输出到仓库根目录
set -eu

PKG=hello-deb
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
ARCH="${1:-amd64}"
case "$ARCH" in
    amd64|arm64) ;;
    *) echo "错误：不支持的架构 '$ARCH'（仅支持 amd64 或 arm64）" >&2; exit 1 ;;
esac

VER="$(tr -d ' \r\n' < "$ROOT/VERSION")"
[ -n "$VER" ] || { echo "错误：VERSION 文件为空" >&2; exit 1; }

# 在独立临时目录中组装包文件，退出时自动清理，不污染工作区
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT HUP INT TERM

mkdir -p "$STAGE/DEBIAN" "$STAGE/usr/bin"
cp "$ROOT/usr/bin/hello-deb" "$STAGE/usr/bin/hello-deb"
cp "$ROOT/DEBIAN/control" "$STAGE/DEBIAN/control"
cp "$ROOT/DEBIAN/postinst" "$STAGE/DEBIAN/postinst"

sed -i "s/^Version:.*/Version: $VER/" "$STAGE/DEBIAN/control"
sed -i "s/^Architecture:.*/Architecture: $ARCH/" "$STAGE/DEBIAN/control"

chmod 755 "$STAGE/usr/bin/hello-deb" "$STAGE/DEBIAN/postinst"
chmod 644 "$STAGE/DEBIAN/control"

OUT="$ROOT/${PKG}_${VER}_${ARCH}.deb"
rm -f "$OUT"
dpkg-deb --build --root-owner-group "$STAGE" "$OUT"
echo "构建完成: $OUT"
