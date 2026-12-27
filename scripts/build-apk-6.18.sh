#!/usr/bin/env bash
# 用已编好的 6.18.54 内核产物，按 --mu300-module-profile 6.18 重新编译 MU300 音频模块并打包 APK。
set -euo pipefail

WORKSPACE="${WORKSPACE:-$HOME/openwrt-build}"
REPO="${REPO:-$HOME/mifi-sip-openwrt}"
export OPENWRT_BUILD_WORKSPACE="$WORKSPACE"
export PATH="$PATH:/usr/local/go/bin"

[ -f "$WORKSPACE/kernels/mu300-6.18.54/Image" ] || {
  echo "缺少 $WORKSPACE/kernels/mu300-6.18.54/Image，请先运行 scripts/build-kernel-6.18.54.sh" >&2; exit 1; }
[ -f "$WORKSPACE/firmware/mu300/agdsp.bin" ] || {
  echo "缺少 $WORKSPACE/firmware/mu300/agdsp.bin，请参考 README 从 mifi-sip-audio-assets 下载" >&2; exit 1; }
[ -d "$REPO/tools" ] || { echo "找不到 mifi-sip-openwrt 仓库：$REPO" >&2; exit 1; }

cd "$REPO"
python3 tools/build.py --apk-local --mu300-module-profile 6.18