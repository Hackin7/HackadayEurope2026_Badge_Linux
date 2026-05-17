#!/bin/bash
# Build Linux for Communicator badge (16MB) without flashing. Run from WSL or Git Bash.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BADGE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
LINUX_DIR="$BADGE_ROOT/esp32s3-linux"
BUILD_DIR="$LINUX_DIR/esp32-linux-build"

if [[ ! -d "$BUILD_DIR" ]]; then
  echo "Missing $BUILD_DIR"
  exit 1
fi

# Unix line endings for shell scripts (Windows checkout may use CRLF)
for f in "$BUILD_DIR"/*.sh; do
  [[ -f "$f" ]] && sed -i 's/\r$//' "$f" 2>/dev/null || true
done

if ! docker image inspect esp32linuxbase &>/dev/null; then
  echo "Building esp32linuxbase..."
  docker build --build-arg DOCKER_USER=builder --build-arg DOCKER_USERID=1000 -t esp32linuxbase "$LINUX_DIR"
fi

echo "Starting build-only (~35+ min). Config: box3.conf (16MB flash)"
docker run --rm --name esp32s3linux-build \
  --user 1000:1000 \
  -v "$BUILD_DIR:/app" \
  --env-file "$LINUX_DIR/settings.cfg" \
  esp32linuxbase /bin/bash /app/rebuild-esp32s3-linux-wifi-buildonly.sh -c box3.conf

echo "Done. Next: pwsh scripts/collect-flash-bundle.ps1"
