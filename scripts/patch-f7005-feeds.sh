#!/usr/bin/env bash
# feeds 安装后、defconfig 前处理 Ruby YJIT 依赖。
# OpenClash 只需要 Ruby 基础运行时；YJIT 会额外触发 Rust/LLVM host 编译。
set -euo pipefail

ZWRT_DIR="${1:?Usage: patch-f7005-feeds.sh <zwrt_dir>}"
RUBY_MAKEFILE="$ZWRT_DIR/feeds/packages/lang/ruby/Makefile"

if [ -f "$RUBY_MAKEFILE" ]; then
  echo "=== Remove Ruby YJIT rust/host dependency ==="
  sed -i -E 's/[[:space:]]RUBY_ENABLE_YJIT:rust\/host//g' "$RUBY_MAKEFILE"
else
  echo "WARN: Ruby Makefile not found: $RUBY_MAKEFILE" >&2
fi
