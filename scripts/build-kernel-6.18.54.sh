#!/usr/bin/env bash
# 编译 mu300-linux 6.18 发行线内核 (Linux 6.18.54) 及模块。
# 产物输出到 $WORKSPACE/kernels/mu300-6.18.54，供 mifi-sip-openwrt 的 --mu300-module-profile 6.18 使用。
set -euo pipefail

WORKSPACE="${WORKSPACE:-$HOME/openwrt-build}"
SRC_REPO="${SRC_REPO:-$HOME/mu300-linux-618-src}"
IMAGE="${IMAGE:-mu300-mainline-build:latest}"
VOLUME="${VOLUME:-mu300-mainline-clean-tf-7-2}"   # 需与 mu300-audio-build-layout.json 中的 volume 一致
KV="6.18.54"
OUT="$WORKSPACE/kernels/mu300-$KV"
UP="$SRC_REPO/upstream"

command -v docker >/dev/null || { echo "需要 Docker" >&2; exit 1; }

if [ ! -d "$UP" ]; then
  git clone --depth 1 --filter=blob:none --sparse -b minikano-openwrt-feats \
    https://github.com/kanoqwq/mu300-linux.git "$SRC_REPO"
  git -C "$SRC_REPO" sparse-checkout set upstream
fi

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  docker build -t "$IMAGE" "$UP"
fi
docker volume inspect "$VOLUME" >/dev/null 2>&1 || docker volume create "$VOLUME" >/dev/null
mkdir -p "$OUT"

run() {
  docker run --rm --pull=never --network=host \
    -e KV="$KV" -e MU300_OUT_DIR=/out \
    -v "$UP":/work:ro \
    -v "$VOLUME":/src \
    -v "$OUT":/out \
    --entrypoint bash "$IMAGE" -c "$1"
}

echo "==> build.sh (Linux $KV)"
run 'bash /work/build.sh'
echo "==> build-modules.sh"
run 'bash /work/build-modules.sh'
echo "完成：$OUT"