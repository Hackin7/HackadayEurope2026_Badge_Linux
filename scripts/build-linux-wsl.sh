#!/bin/bash
# Phase 1: build + interactive flash via WSL (attach badge USB with usbipd first).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BADGE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
LINUX_DIR="$BADGE_ROOT/esp32s3-linux"
DEVICE="${ESP32_DEVICE:-/dev/ttyACM0}"

if [[ ! -d "$LINUX_DIR/esp32-linux-build" ]]; then
  echo "Missing $LINUX_DIR — run: git clone --recursive https://github.com/hpsaturn/esp32s3-linux.git"
  exit 1
fi

cd "$LINUX_DIR"
if ! docker image inspect esp32linuxbase &>/dev/null; then
  echo "Building esp32linuxbase..."
  docker build --build-arg DOCKER_USER="$USER" --build-arg DOCKER_USERID="$(id -u)" -t esp32linuxbase .
fi

echo "Starting Linux build (~35 min). Device: $DEVICE"
echo "Attach USB in WSL: usbipd list && usbipd bind --busid ... && usbipd attach --wsl --busid ..."

docker run --rm -it --name esp32s3linux \
  --user="$(id -u):$(id -g)" \
  -v "$LINUX_DIR/esp32-linux-build:/app" \
  --env-file settings.cfg \
  --device="$DEVICE" \
  esp32linuxbase ./rebuild-esp32s3-linux-wifi.sh -c box3.conf
