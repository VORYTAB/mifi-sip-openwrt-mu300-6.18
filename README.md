# mifi-sip-openwrt MU300 Linux 6.18.54 音频适配

为 [kanoqwq/mifi-sip-openwrt](https://github.com/kanoqwq/mifi-sip-openwrt) 的 MU300 音频模块补充 **Linux 6.18.54 内核发行线**（mu300-linux `-k6.18.54` 固件）的构建配方与可安装 APK。

> 非官方适配，与上游作者无关。仅重新编译，未修改上游任何源码。

## 解决什么问题

mifi-sip-openwrt 官方发布的 APK（`e5-sip-gateway 0.4.0-r26`）内置的 29 个 MU300 音频内核模块是按 **Linux 7.2.8** 编译的（`vermagic=7.2.8 ...`），而 mu300-linux 的 6.18 发行线固件是 **Linux 6.18.54**。在 6.18.54 固件上加载音频模块会报 vermagic 不匹配：

```
agdsp_access: version magic '7.2.8 SMP preempt mod_unload aarch64' should be '6.18.54 SMP mod_unload aarch64'
```

于是 `/proc/asound` 不会出现，`/run/e5-sip/mu300-audio.json` 不会生成，网关 `audio_ready=false`、`audio_reason=mu300_audio_not_initialized`，网页电话 / Linphone 拨号时报 `mu300_audio_not_initialized`。

## 解决方式

1. 用 mu300-linux（`minikano-openwrt-feats` 分支）自带的 `upstream/build.sh`、`build-modules.sh` 编译 Linux 6.18.54 + MU300 模块；
2. 用 mifi-sip-openwrt 的 `python3 tools/build.py --apk-local --mu300-module-profile 6.18` 按 6.18.54 内核重新编译 29 个 MU300 音频模块并重新打包 APK。

| 项目 | 值 |
| --- | --- |
| 内核 | Linux 6.18.54（mu300-linux 补丁） |
| 音频模块 | 29 个，`vermagic=6.18.54 SMP mod_unload aarch64` |
| APK | `e5-sip-gateway 0.4.0-r26`（基于 mifi-sip-openwrt `193ae76`） |
| 前置条件 | 启动时音频 DDR 已预留（`/proc/iomem` 中 `af700000-afffffff : reserved`），F50 的 6.18 固件已具备 |

## 下载

从本仓库的 **Releases** 下载：`e5-sip-gateway-0.4.0-r26-k6.18.54-aarch64.apk`

```
SHA-256: ecdc041e3b123648d328b938bb00267ce50c8ed2ffc726de97e44bd7f4c7947c
```

## 上游资料离线归档

为防上游仓库或发布资产被删除 / 改写，Release [**upstream-archive-20261227**](https://github.com/VORYTAB/mifi-sip-openwrt-mu300-6.18/releases/tag/upstream-archive-20261227) 保存了全部上游资料快照（`upstream-archive-20261227.tar.zst`，180,848,637 字节，SHA-256 `cc3fae1bd655a24457e2bf49728ba9ff2e602bb66b7f3cd1cee8bd9cea2b0e98`）：mifi-sip-openwrt @`193ae76`、mu300-linux @`b9c7c6c`、mifi-sip-audio-assets @`824028e`（tag `audio-r26`）、audio-r26 三个发布资产，以及 `linux-6.18.54.tar.xz` 与 `sha256sums.asc`。内容清单、校验方法与离线使用方式见 [UPSTREAM-ARCHIVE.md](UPSTREAM-ARCHIVE.md)。

## 安装（在随身 WiFi 上）

```sh
# 0) 备份现有配置（/etc/e5-sip 不在安装包内，重装不会覆盖）
cp -a /etc/e5-sip /root/e5-sip-backup-$(date +%Y%m%d)

# 1) 上传 APK（旧版 dropbear 没有 sftp-server，建议加 -O 走传统 scp 协议）
scp -O e5-sip-gateway-0.4.0-r26-k6.18.54-aarch64.apk root@192.168.77.1:/tmp/e5-sip-gateway.apk

# 2) 安装（与官方同版本号，必须加 --force-reinstall）
apk add --allow-untrusted --force-reinstall /tmp/e5-sip-gateway.apk
rm -f /tmp/e5-sip-gateway.apk
```

也可以直接用 `scripts/install-mifi.sh <apk> [root@设备地址]` 完成上传、备份、安装和校验。

安装包的 post-upgrade 脚本会自动重启 `e5-sip-gateway` 服务（检测到正在通话时不会重启，需手动 `/etc/init.d/e5-sip-gateway restart`）。

## 验证

```sh
cat /run/e5-sip/mu300-audio.json | grep -o '"initialized": *true'   # 应输出 "initialized": true
cat /proc/asound/pcm                                                # 应出现 FE_ST_VOICE / FE_ST_VOICE_PCM_P / FE_ST_DUMP
echo '{}' | /usr/sbin/e5-sip-gateway rpc call status | jsonfilter -e '@.audio_ready'   # 应输出 true
```

实测记录（F50，固件 `mu300-openwrt-25.12.5-r20261218.175805-g1b37975a-s94a726dc-k6.18.54`，内核 6.18.54）：

- `/usr/lib/e5-sip/mu300-audio/BUILD.json` 的 `kernel_release` 为 `6.18.54`
- `/run/e5-sip/mu300-audio.json`：`"initialized": true`，29 个模块全部加载
- `/proc/asound/pcm`：出现 `FE_ST_VOICE`、`FE_ST_VOICE_PCM_P`、`FE_ST_DUMP` 等端点
- `rpc call status`：`audio_ready: true`、`audio_reason: ""`、`voice_ready: true`
- 手机 Linphone（SIP 客户端）注册与拨号正常

## 从源码自行构建

环境：Linux x86_64、Docker、Python 3、Go 1.26.10（`/usr/local/go/bin`）、Node.js、git、curl。磁盘预留约 15 GB。

### 1) 编译 Linux 6.18.54 内核与模块

```sh
git clone --depth 1 --filter=blob:none --sparse -b minikano-openwrt-feats \
  https://github.com/kanoqwq/mu300-linux.git ~/mu300-linux-618-src
git -C ~/mu300-linux-618-src sparse-checkout set upstream

# 首次构建镜像（Ubuntu 26.04 + aarch64 交叉编译工具链）
docker build -t mu300-mainline-build:latest ~/mu300-linux-618-src/upstream

scripts/build-kernel-6.18.54.sh
```

产物：`~/openwrt-build/kernels/mu300-6.18.54/`（`Image`、`kernel.config`、`ums9620-mu300.dtb`、`modules/` 等）。

### 2) 重新打包 APK

```sh
git clone https://github.com/kanoqwq/mifi-sip-openwrt.git ~/mifi-sip-openwrt
cd ~/mifi-sip-openwrt && git checkout 193ae76   # 本文验证过的提交（0.4.0-r26）

# 6.18 音频编译需要 agdsp.bin，来自上游公开的音频资产发布（audio-r26）
mkdir -p ~/openwrt-build/firmware/mu300
curl -fL -o ~/openwrt-build/firmware/mu300/agdsp.bin \
  https://github.com/kanoqwq/mifi-sip-audio-assets/releases/download/audio-r26/agdsp.bin
sha256sum ~/openwrt-build/firmware/mu300/agdsp.bin
# 378ceea78dbf013e10625e71efd6fab487d727e371884ae8daf078da2828b937

scripts/build-apk-6.18.sh
```

产物：`~/mifi-sip-openwrt/out/releases/<task>/e5-sip-gateway-0.4.0-r26.apk`。

> 说明：`mifi-sip-openwrt/tools/mu300-audio-build-layout.json` 里写死了 Docker 卷名 `mu300-mainline-clean-tf-7-2` 与镜像 `mu300-mainline-build:latest`；上面的脚本默认沿用这两个名字。若要改卷名/镜像，复制一份 layout JSON 修改后用环境变量 `E5_SIP_MU300_AUDIO_LAYOUT=/path/to/layout.json` 指定。

## 仓库内容

- `scripts/build-kernel-6.18.54.sh` — 编译 Linux 6.18.54 + MU300 模块（Docker）
- `scripts/build-apk-6.18.sh` — 用 `--apk-local --mu300-module-profile 6.18` 编译音频模块并打包 APK
- `scripts/install-mifi.sh` — 通过 SSH 上传、备份、安装并校验

> 注：脚本经 GitHub 网页上传，克隆后默认没有可执行位；如直接运行报 `Permission denied`，请先执行 `chmod +x scripts/*.sh`，或用 `bash scripts/xxx.sh` 运行。

## 上游与许可

- [kanoqwq/mifi-sip-openwrt](https://github.com/kanoqwq/mifi-sip-openwrt)（GPL-3.0）
- [kanoqwq/mu300-linux](https://github.com/kanoqwq/mu300-linux)
- [kanoqwq/mifi-sip-audio-assets](https://github.com/kanoqwq/mifi-sip-audio-assets)

本仓库的脚本与重新打包的 APK 均遵循 **GPL-3.0**，全部源代码可从上述上游仓库及本仓库脚本获得。APK 内包含的 `agdsp.bin` 等 DSP 固件来自上游公开音频资产发布，未在本仓库重复分发。