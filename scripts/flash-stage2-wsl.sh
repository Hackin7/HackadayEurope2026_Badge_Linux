#!/bin/bash
# Flash linux / rootfs / etc via parttool inside Docker (run from WSL after usbipd attach).
set -euo pipefail

DEVICE="${ESP32_DEVICE:-/dev/ttyACM0}"
BAUD="${ESP32_BAUD:-2000000}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BADGE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$BADGE_ROOT/esp32s3-linux/esp32-linux-build"
BUNDLE_DIR="$BADGE_ROOT/flash-bundle"
LINUX_DIR="$BADGE_ROOT/esp32s3-linux"

for f in xipImage rootfs.cramfs etc.jffs2; do
  [[ -f "$BUNDLE_DIR/$f" ]] || { echo "Missing $BUNDLE_DIR/$f — run collect-flash-bundle.ps1"; exit 1; }
done

if [[ ! -d "$BUILD_DIR/build/esp-hosted" ]]; then
  echo "Missing esp-hosted build tree under $BUILD_DIR/build"
  exit 1
fi

if ! docker image inspect esp32linuxbase &>/dev/null; then
  echo "Build esp32linuxbase first (build-linux-docker.ps1)"
  exit 1
fi

echo "Device: $DEVICE (badge must be attached to WSL via usbipd)"
echo "Flashing linux, rootfs, etc partitions..."

docker run --rm -it \
  --device="$DEVICE" \
  -v "$BUILD_DIR:/app" \
  -v "$BUNDLE_DIR:/bundle:ro" \
  --env-file "$LINUX_DIR/settings.cfg" \
  esp32linuxbase bash -ec "
set -e
cd /app/build/esp-hosted/esp_hosted_ng/esp/esp_driver/esp-idf
. ./export.sh
cd ../network_adapter
PT=\"parttool.py -b $BAUD -p $DEVICE\"
echo '=== linux (kernel) ==='
\$PT write_partition --partition-name linux --input /bundle/xipImage
echo '=== rootfs ==='
echo 'Put badge in download mode if prompted (GPIO0 + reset), then press Enter'
read -r
\$PT write_partition --partition-name rootfs --input /bundle/rootfs.cramfs
echo '=== etc ==='
echo 'Put badge in download mode if needed, then press Enter'
read -r
\$PT write_partition --partition-name etc --input /bundle/etc.jffs2
echo 'Stage 2 complete.'
"

echo "Open serial console on Windows (COM port) to verify Linux on USB CDC."
