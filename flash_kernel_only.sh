#!/system/bin/sh
# flash_kernel_only.sh —— 只替换内核，不安装任何模块
# 用法：su -c "sh flash_kernel_only.sh /sdcard/Download/DSH-Go/Haruhi-KernelOnly-26w37f.zip"
# 可选：BOOT_PART=/dev/block/by-name/boot 覆盖目标分区；YES=1 跳过确认
set -u
ZIP="${1:-}"
[ -n "$ZIP" ] || { echo "用法: sh $0 <zip>"; exit 1; }
[ -f "$ZIP" ] || { echo "找不到 $ZIP"; exit 1; }
[ "$(id -u)" = "0" ] || { echo "需要 root"; exit 1; }

BOOT="${BOOT_PART:-/dev/block/by-name/boot}"
[ -e "$BOOT" ] || BOOT=/dev/block/by-name/boot_a
[ -e "$BOOT" ] || { echo "找不到 boot 分区"; exit 1; }

W=/data/local/tmp/kflash
[ -d /data/local/tmp ] || W=/tmp/kflash
rm -rf "$W"; mkdir -p "$W" || exit 1
cd "$W" || exit 1

echo "[*] 解压 $ZIP"
if command -v unzip >/dev/null 2>&1; then
    unzip -o -q "$ZIP" -d "$W/x" || { echo "解压失败"; exit 1; }
elif command -v busybox >/dev/null 2>&1; then
    busybox unzip -o "$ZIP" -d "$W/x" >/dev/null || { echo "解压失败"; exit 1; }
else
    echo "没有 unzip / busybox"; exit 1
fi

MB="$W/x/tools/magiskboot"
[ -f "$MB" ] || { echo "zip 里没有 tools/magiskboot"; exit 1; }
chmod 755 "$MB"

SRC="$W/x/Image.gz"
[ -f "$SRC" ] || SRC="$W/x/Image"
[ -f "$SRC" ] || { echo "zip 里没有 Image/Image.gz"; exit 1; }
case "$SRC" in
    *.gz) gunzip -c "$SRC" > "$W/Image" ;;
    *)    cp "$SRC" "$W/Image" ;;
esac
[ -s "$W/Image" ] || { echo "内核解压失败"; exit 1; }
echo "[*] 新内核: $(ls -l "$W/Image" | awk '{print $5}') bytes"

echo "[*] 备份 $BOOT"
mkdir -p /sdcard/haruhi_backup
BK="/sdcard/haruhi_backup/boot_$(date +%Y%m%d_%H%M%S).img"
dd if="$BOOT" of="$BK" bs=4M 2>/dev/null || { echo "备份失败，停止"; exit 1; }
echo "    备份: $BK"

echo "[*] 拆当前 boot"
dd if="$BOOT" of="$W/boot.img" bs=4M 2>/dev/null
"$MB" unpack -n "$W/boot.img" >/dev/null 2>&1 || { echo "magiskboot 解包失败"; exit 1; }
[ -f kernel ] || { echo "解包后没有 kernel"; exit 1; }

KFMT="$(head -c 4 kernel | od -An -tx1 2>/dev/null | tr -d ' \n')"
case "$KFMT" in
    1f8b*)  echo "[*] 原内核 gzip，保持 gzip"; gzip -9 -c "$W/Image" > kernel ;;
    *)      echo "[*] 原内核未压缩，写入裸 Image"; cp "$W/Image" kernel ;;
esac

echo "[*] 重打包"
"$MB" repack "$W/boot.img" "$W/new-boot.img" >/dev/null 2>&1 || { echo "repack 失败"; exit 1; }
[ -s "$W/new-boot.img" ] || { echo "repack 输出为空"; exit 1; }
echo "    新 boot: $(ls -l "$W/new-boot.img" | awk '{print $5}') bytes"

if [ "${YES:-0}" != "1" ]; then
    printf '写入 %s ？输入 YES: ' "$BOOT"
    read -r a
    [ "$a" = "YES" ] || { echo "已取消"; exit 1; }
fi

echo "[*] 写入"
dd if="$W/new-boot.img" of="$BOOT" bs=4M 2>/dev/null || { echo "写入失败"; exit 1; }
sync
echo "[+] 完成，重启生效：reboot"
echo "    失败回滚：dd if=$BK of=$BOOT bs=4M && sync"
