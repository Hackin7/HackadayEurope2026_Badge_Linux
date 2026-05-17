#!/bin/bash
set -eu
export PATH=/app/build/autoconf-2.71/root/bin:/usr/sbin:/usr/bin:/sbin:/bin
ESP_HOSTED_CONFIG=sdkconfig.defaults.esp32s3.16n16r
cd /app/build/esp-hosted/esp_hosted_ng/esp/esp_driver
cmake .
cd esp-idf
. export.sh
cd ../network_adapter
idf.py set-target esp32s3
cp "$ESP_HOSTED_CONFIG" sdkconfig
idf.py build
test -f build/network_adapter.bin
test -f build/bootloader/bootloader.bin
echo "Stage 1 binaries ready (network_adapter + bootloader)"
