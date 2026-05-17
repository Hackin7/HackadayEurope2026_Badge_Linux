#!/bin/bash
# Apply badge linux/ overlays into a Docker volume build tree (/app/build).
set -eu
export PATH=/app/build/autoconf-2.71/root/bin:/usr/sbin:/usr/bin:/sbin:/bin
export XTENSA_GNU_CONFIG=/app/build/xtensa-dynconfig/esp32s3.so

BR_O=/app/build/build-buildroot-esp32s3_box3
KDIR="$BR_O/build/linux-xtensa-6.11-esp32-tag"
KDT="$KDIR/arch/xtensa/boot/dts"
TINY="$KDIR/drivers/gpu/drm/tiny"
BR_BOARD=/app/build/buildroot/board/espressif/esp32s3
BADGE_OVERLAY="$BR_BOARD/hackaday_badge_overlay"

cp /patch/linux_defconfig "$BR_BOARD/box3_linux.config"
cp /patch/hackaday-sc09.dts "$KDT/hackaday-sc09.dts"
mkdir -p "$KDIR/firmware"
cp /patch/er-tft2.79-1.bin "$KDIR/firmware/"

cp /patch/panel-mipi-dbi.c "$TINY/panel-mipi-dbi.c"

rm -rf "$BADGE_OVERLAY"
cp -a /patch/rootfs_overlay "$BADGE_OVERLAY"

CFG="$BR_O/.config"
/app/build/buildroot/utils/config --file "$CFG" --set-str BR2_ROOTFS_OVERLAY \
  "board/espressif/esp32s3/rootfs_overlay board/espressif/esp32s3/hackaday_badge_overlay"

while IFS= read -r line; do
  case "$line" in
    ''|'#'*) continue ;;
    BR2_*=y)
      key="${line%%=y}"
      /app/build/buildroot/utils/config --file "$CFG" --enable "$key"
      ;;
    BR2_*=n)
      key="${line%%=n}"
      /app/build/buildroot/utils/config --file "$CFG" --disable "$key"
      ;;
  esac
done < /patch/buildroot.fragment

make -C /app/build/buildroot O="$BR_O" syncconfig

echo "Badge linux patches applied."
