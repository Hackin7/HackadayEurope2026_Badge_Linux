#!/bin/bash
set -eu
export PATH=/app/build/autoconf-2.71/root/bin:/usr/sbin:/usr/bin:/sbin:/bin
export XTENSA_GNU_CONFIG=/app/build/xtensa-dynconfig/esp32s3.so
/bin/bash /apply-badge-linux.sh
cd /app/build
nice make -C buildroot O=/app/build/build-buildroot-esp32s3_box3 linux-rebuild
test -f /app/build/build-buildroot-esp32s3_box3/images/xipImage
echo xipImage ready
