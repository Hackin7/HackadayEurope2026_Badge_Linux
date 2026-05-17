# Build esp32linuxbase Docker image (Phase 0). Run once; takes several minutes.
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
$LinuxDir = Join-Path $BadgeHacking "esp32s3-linux"
if (-not (Test-Path $LinuxDir)) {
    Write-Error "Clone esp32s3-linux first: badgehacking/esp32s3-linux"
}
Set-Location $LinuxDir
Write-Host "Building Docker image esp32linuxbase in $LinuxDir ..."
docker build --build-arg DOCKER_USER=builder --build-arg DOCKER_USERID=1000 -t esp32linuxbase .
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "Done. Image: esp32linuxbase"
