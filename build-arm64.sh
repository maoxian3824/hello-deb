#!/bin/sh
# build-arm64.sh — 构建 arm64 (aarch64) deb 包（委托给 build.sh 统一逻辑）
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
exec sh "$ROOT/build.sh" arm64
