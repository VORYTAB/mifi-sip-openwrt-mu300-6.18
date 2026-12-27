#!/usr/bin/env bash
# 用法: scripts/install-mifi.sh <apk> [root@192.168.77.1]
# 上传 APK 到随身 WiFi，备份 /etc/e5-sip，覆盖安装并校验音频状态。
set -euo pipefail

APK="${1:?用法: scripts/install-mifi.sh <apk> [root@设备地址]}"
DEVICE="${2:-root@192.168.77.1}"
[ -f "$APK" ] || { echo "找不到 APK: $APK" >&2; exit 1; }

echo "==> 上传 $APK 到 $DEVICE:/tmp/e5-sip-gateway-6.18.apk"
scp -O "$APK" "$DEVICE:/tmp/e5-sip-gateway-6.18.apk"

ssh "$DEVICE" '
set -e
BK="/root/e5-sip-backup-$(date +%Y%m%d-%H%M%S)"
cp -a /etc/e5-sip "$BK"
echo "已备份 /etc/e5-sip -> $BK"
apk add --allow-untrusted --force-reinstall /tmp/e5-sip-gateway-6.18.apk
rm -f /tmp/e5-sip-gateway-6.18.apk
sleep 5
grep -m1 kernel_release /usr/lib/e5-sip/mu300-audio/BUILD.json
cat /run/e5-sip/mu300-audio.json 2>/dev/null | head -c 300; echo
echo "{}" | /usr/sbin/e5-sip-gateway rpc call status | jsonfilter -e "@.audio_ready"
'