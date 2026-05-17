#!/bin/bash
set -eu
export PATH=/app/build/autoconf-2.71/root/bin:/usr/sbin:/usr/bin:/sbin:/bin
export XTENSA_GNU_CONFIG=/app/build/xtensa-dynconfig/esp32s3.so
/bin/bash /apply-badge-linux.sh
cd /app/build
BR_O=/app/build/build-buildroot-esp32s3_box3
nice make -C buildroot O="$BR_O" libevdev evtest
nice make -C buildroot O="$BR_O"
test -f /app/build/build-buildroot-esp32s3_box3/images/rootfs.cramfs
echo rootfs.cramfs ready
