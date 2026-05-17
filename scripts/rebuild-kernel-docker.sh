#!/bin/bash
set -eu
export PATH=/app/build/autoconf-2.71/root/bin:/usr/sbin:/usr/bin:/sbin:/bin
export XTENSA_GNU_CONFIG=/app/build/xtensa-dynconfig/esp32s3.so
KDT=/app/build/build-buildroot-esp32s3_box3/build/linux-xtensa-6.11-esp32-tag/arch/xtensa/boot/dts
cp /patch/linux_defconfig /app/build/buildroot/board/espressif/esp32s3/box3_linux.config
cp /patch/hackaday-sc09.dts "$KDT/hackaday-sc09.dts"
cd /app/build
nice make -C buildroot O=/app/build/build-buildroot-esp32s3_box3 linux-rebuild
test -f /app/build/build-buildroot-esp32s3_box3/images/xipImage
echo xipImage ready
