# Quick Linux build status (Docker volume or local sync tree).
param(
    [string]$DockerVolume = "esp32s3linux-build",
    [string]$Container = "esp32s3linux-build"
)
$ErrorActionPreference = "Continue"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
$syncBuild = Join-Path $BadgeHacking "esp32s3-linux\esp32-linux-build\build"
$img = "build-buildroot-esp32s3_box3/images"

Write-Host "=== Container ==="
docker ps -a --filter "name=$Container" --format "table {{.Names}}\t{{.Status}}"

Write-Host "`n=== Docker volume artifacts ==="
$check = @(
    "build/crosstool-NG/builds/xtensa-esp32s3-linux-uclibcfdpic/bin/xtensa-esp32s3-linux-uclibcfdpic-gcc",
    "build/$img/xipImage",
    "build/$img/rootfs.cramfs",
    "build/$img/etc.jffs2",
    "build/esp-hosted/esp_hosted_ng/esp/esp_driver/network_adapter/build/bootloader.bin"
)
foreach ($f in $check) {
    docker run --rm -v "${DockerVolume}:/app" esp32linuxbase test -f "/app/$f" 2>$null
    $ok = if ($LASTEXITCODE -eq 0) { "OK" } else { "missing" }
    Write-Host "  [$ok] $f"
}

if (Test-Path $syncBuild) {
    Write-Host "`n=== Synced tree ($syncBuild) ==="
    foreach ($name in @("xipImage", "rootfs.cramfs", "etc.jffs2")) {
        $p = Join-Path $syncBuild "$img/$name"
        Write-Host "  $(if (Test-Path $p) { 'OK' } else { 'missing' }) $name"
    }
}

Write-Host "`n=== Recent log (container) ==="
docker logs --tail 8 $Container 2>$null
