# 上游资料离线归档

为防止上游仓库 / 发布资产被删除、改写，本仓库在 Release
[**upstream-archive-20261227**](https://github.com/VORYTAB/mifi-sip-openwrt-mu300-6.18/releases/tag/upstream-archive-20261227)
中保存了一份完整的上游资料快照（2026-12-27 制作）。

## 下载

- Release 页面：<https://github.com/VORYTAB/mifi-sip-openwrt-mu300-6.18/releases/tag/upstream-archive-20261227>
- 归档包：<https://github.com/VORYTAB/mifi-sip-openwrt-mu300-6.18/releases/download/upstream-archive-20261227/upstream-archive-20261227.tar.zst>（180,848,637 字节，zstd 压缩 tar，解开后 224,725,372 字节）
- 校验文件：<https://github.com/VORYTAB/mifi-sip-openwrt-mu300-6.18/releases/download/upstream-archive-20261227/upstream-archive-20261227.tar.zst.sha256>

```sh
curl -LO https://github.com/VORYTAB/mifi-sip-openwrt-mu300-6.18/releases/download/upstream-archive-20261227/upstream-archive-20261227.tar.zst
curl -LO https://github.com/VORYTAB/mifi-sip-openwrt-mu300-6.18/releases/download/upstream-archive-20261227/upstream-archive-20261227.tar.zst.sha256
sha256sum -c upstream-archive-20261227.tar.zst.sha256   # 期望: OK
tar --zstd -xf upstream-archive-20261227.tar.zst
```

归档包 SHA-256：

```
cc3fae1bd655a24457e2bf49728ba9ff2e602bb66b7f3cd1cee8bd9cea2b0e98  upstream-archive-20261227.tar.zst
```

## 归档内容

解开后目录为 `upstream-archive-20261227/`：

| 路径 | 来源 | 固定版本 | 说明 |
| --- | --- | --- | --- |
| `repos/mifi-sip-openwrt/` | [kanoqwq/mifi-sip-openwrt](https://github.com/kanoqwq/mifi-sip-openwrt) | `193ae76eceae013ed267bd31f8ac02ed932bd400`（main，0.4.0-r26，2026-12-26） | GPL-3.0；工作树快照（不含 `.git`，不含 `out/` 构建产物） |
| `repos/mu300-linux/` | [kanoqwq/mu300-linux](https://github.com/kanoqwq/mu300-linux) | `b9c7c6cdca6a8d4ad9eab7c88e02e51d0b416a4c`（分支 `minikano-openwrt-feats`，2026-12-24） | 完整工作树快照（含稀疏检出之外的顶层目录，不含 `.git`） |
| `repos/mifi-sip-audio-assets/` | [kanoqwq/mifi-sip-audio-assets](https://github.com/kanoqwq/mifi-sip-audio-assets) | `824028e5726423d64b4282a108718af637c3d9e4`（tag `audio-r26`） | 仅 README.md |
| `audio-r26/` | 上游 Release [audio-r26](https://github.com/kanoqwq/mifi-sip-audio-assets/releases/tag/audio-r26) | 资产原样下载 | `agdsp.bin`、`mu300-audio-module-candidate-aarch64.tar.gz`、`pro-audio-module-candidate-aarch64.tar.gz`，另附 `release.json` 与 `SHA256SUMS.expected` |
| `kernel/` | <https://cdn.kernel.org/pub/linux/kernel/v6.x/> | Linux 6.18.54 | `linux-6.18.54.tar.xz` + 同目录 `sha256sums.asc`（已按清单中的 SHA-256 校验通过） |
| `README.md` | 本仓库 | — | 归档说明 |
| `SHA256SUMS` | 本仓库 | — | 归档内 4,531 个文件的逐文件 SHA-256 |
| `TREE-SHA256` | 本仓库 | — | 各目录树的整体校验和 |

> 归档只取构建 6.18.54 音频适配所需的精确提交快照，不包含 `.git` 历史，也不包含任何构建产物
> （`mifi-sip-openwrt/out/`、`openwrt-build/` 等）。

### audio-r26 资产校验

| 文件 | 大小（字节） | SHA-256 |
| --- | --- | --- |
| `agdsp.bin` | 6,291,456 | `378ceea78dbf013e10625e71efd6fab487d727e371884ae8daf078da2828b937` |
| `mu300-audio-module-candidate-aarch64.tar.gz` | 8,402,675 | `1d6a93459adf564a14cc3ef82043894fecf8f66c8ca8964aa1c9fe178916cb98` |
| `pro-audio-module-candidate-aarch64.tar.gz` | 6,023,895 | `12c1edb09716d4cdca3f9fce1bdf3cef661a803282c2ac126cd9661be6b45dbc` |

以上哈希与上游 GitHub Release 页面公布的 digest 一致。

### kernel

| 文件 | 大小（字节） | SHA-256 |
| --- | --- | --- |
| `kernel/linux-6.18.54.tar.xz` | 154,801,608 | `9df30b02dd8102bbd0be52556288ef6889ddbe7f1ddb96fbf847d0becf3eacac` |
| `kernel/sha256sums.asc` | 267,101 | — |

`linux-6.18.54.tar.xz` 的 SHA-256 与同目录 `sha256sums.asc` 清单中的记录一致（`grep ' linux-6.18.54.tar.xz$' sha256sums.asc | sha256sum -c -`）。

## 校验归档内文件

```sh
tar --zstd -xf upstream-archive-20261227.tar.zst
cd upstream-archive-20261227
sha256sum -c SHA256SUMS | tail -n 3      # 4531 个文件，全部 OK
cat TREE-SHA256
```

### TREE-SHA256（目录树整体校验和）

| 目录 | SHA-256 |
| --- | --- |
| `repos/mifi-sip-openwrt` | `c2b04effd1002ab44c42d02bb07b3cdf4c39d65112a4f37ed13c263be85190a6` |
| `repos/mu300-linux` | `0350c7294e20e150015f058f83d74887910356becd67197aaeccdb15b42f4542` |
| `repos/mifi-sip-audio-assets` | `c1852a2abcc5fdca846a08ae927b1f2aabcb31b93c5356a834a52e6132ad40a7` |
| `audio-r26` | `73a854673167d04290ec2568762cf9c97d697b3f1a845136d60a2f143b11b95f` |
| `kernel` | `a5ad052acbfde2d38f4f9ff062f1a0d454e98c3acafd7596f85bdf8d154fc27c` |

## 离线使用（上游不可用时）

- `repos/mifi-sip-openwrt/` → 作为 `~/mifi-sip-openwrt`；
- `repos/mu300-linux/` → 作为 `~/mu300-linux-618-src`（`upstream/build.sh` 等脚本在其内）；
- `audio-r26/agdsp.bin` → 复制到 `~/openwrt-build/firmware/mu300/agdsp.bin`；
- `kernel/linux-6.18.54.tar.xz` → 代替 `upstream/build.sh` 从 cdn.kernel.org 下载的内核源码包
  （在构建机 Docker 卷的 `/src` 内解压即可，详见 `repos/mu300-linux/upstream/build.sh`）。

## 许可

- mifi-sip-openwrt：GPL-3.0
- mu300-linux：上游未声明标准许可证（GitHub 识别为 NOASSERTION），本归档仅作历史留存，版权归原作者
- mifi-sip-audio-assets 发布资产与 Linux 内核：见各自上游条款（Linux 内核为 GPL-2.0）

本归档仅为上游资料的未修改副本。若上游恢复或仍可访问，请优先使用上游原始地址。