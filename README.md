# OnePlus 13 (PJZ110) · 6.6.118 + BakaSU 35308 干净内核

A clean AnyKernel3 kernel package for **OnePlus 13 / PJZ110 (SM8750, ColorOS 17 / Android 17)**.

| | |
| --- | --- |
| Kernel | `6.6.118-android15-8-g29d86c5fc9dd-abogki428889875-4k` |
| Root | BakaSU **35308 内置**（uapi 6） |
| Manager | BakaSU / ReSukiSU **35252**（uapi 6） |
| Hide | **SUSFS v2.4.0**（SUS_PATH / SUS_MOUNT / SUS_KSTAT / SPOOF_UNAME / SPOOF_CMDLINE / OPEN_REDIRECT / SUS_MAP / HIDE_SYMBOLS / PRIORITY_UID_FILTER / LOG） |
| Sched | WALT + **风驰 HMBIRD / sched_ext**（`/proc/hmbird_sched/*`） |
| IO | **ADIOS**（默认调度器，sda~sdf 均 `[adios]`） |
| Net | IPset、BBR |
| Safety | BBG 基带保护、CFI_CLANG、BTF、kallsyms_all、kprobes |
| 不含 | KPM、User/PID ns、SYSVIPC、NTSYNC、kFAS（Haruhi 私有） |

## 干净版做了什么

相对上游 AnyKernel3 包：

- 删除 `kpn.zip`（KernelPatch Next 模块）；
- 删除 `anykernel.sh` 里两段 `ksud module install`（不再自动装 zram / kpn）；
- 只替换 boot 分区内核，不碰 vbmeta、不动 ramdisk。

## 刷入

**方式一（推荐，需已有 root）**：

```sh
su -c "sh flash_kernel_only.sh AnyKernel3_BakaSU_35308_Clean.zip"
# 脚本会先 dd 备份 boot 到 /sdcard/haruhi_backup/
```

**方式二**：TWRP / OrangeFox 直接刷 zip。

## 验证

```sh
su -c "uname -r"          # 6.6.118-android15-8-g29d86c5fc9dd-abogki428889875-4k
su -c "ksud debug info"   # uapi_version: 6 / lkm: false
su -c "cat /sys/block/sda/queue/scheduler"   # 应含 [adios]
su -c "cat /proc/hmbird_sched/scx_enable"    # 进游戏后应变 1
```

## 回滚

```sh
su -c "ls /sdcard/haruhi_backup/"
su -c "dd if=/sdcard/haruhi_backup/boot_<时间>.img of=/dev/block/by-name/boot bs=4M && sync && reboot"
```

## 管理器配对（重要）

内核对 uapi 做硬校验，管理器与内核必须同为 **uapi 6**：

| 管理器 | uapi | 是否可用 |
| --- | --- | --- |
| **35252**（本仓库附带） | 6 | ✅ |
| 35308（main） | 6 | ✅ |
| 35171（v4.2.0-rc3 正式版） | 4 | ❌ 会报 UAPI mismatch |

## 注意

- `do.devicecheck=0`，包不校验机型，**仅用于 OnePlus 13 / PJZ110**；刷前务必备份 boot。
- zram 为 vendor 模块，本包不提供 `zram.ko`（上游包也未提供）。
- 已有 root 时建议用 `flash_kernel_only.sh`，备份和回滚都更省事。

## Credits

- Kernel build: [cctv18](https://github.com/cctv18/oppo_oplus_realme_sm8750) / [biuini](https://github.com/biuini/sm8750-kbuild)
- Root: [Baka-SU/BakaSU](https://github.com/Baka-SU/BakaSU)
- AnyKernel3: osm0sis

## SHA256

见 `SHA256SUMS`。
