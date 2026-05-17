# Copy build tree from Docker volume to Windows esp32-linux-build/build (for collect-flash-bundle.ps1).
param([string]$Volume = "esp32s3linux-build")
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
$BuildDir = Join-Path $BadgeHacking "esp32s3-linux\esp32-linux-build"
$dst = $BuildDir -replace '\\', '/'

docker run --rm `
    -v "${Volume}:/app" `
    -v "${dst}:/dst" `
    esp32linuxbase bash -c "if [ -d /app/build ]; then rm -rf /dst/build && cp -a /app/build /dst/build && echo synced; else echo 'no /app/build yet'; exit 1; fi"

Write-Host "Synced build/ to $BuildDir"
