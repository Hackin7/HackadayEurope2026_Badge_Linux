# Collect flash-bundle/ from Docker volume (avoids full NTFS sync of build tree).
param(
    [string]$DockerVolume = "esp32s3linux-build",
    [string]$BuildrootConfig = "esp32s3_box3"
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
$BundleDir = Join-Path $BadgeHacking "flash-bundle"
$CmdlineRef = Join-Path $BadgeHacking "linux-etc\cmdline"
$br = "build/build-buildroot-$BuildrootConfig/images"
$esp = "build/esp-hosted/esp_hosted_ng/esp/esp_driver/network_adapter/build"

$map = @{
    "xipImage"            = "/app/$br/xipImage"
    "rootfs.cramfs"       = "/app/$br/rootfs.cramfs"
    "etc.jffs2"           = "/app/$br/etc.jffs2"
    "bootloader.bin"      = "/app/$esp/bootloader/bootloader.bin"
    "partition-table.bin" = "/app/$esp/partition_table/partition-table.bin"
    "network_adapter.bin" = "/app/$esp/network_adapter.bin"
}

New-Item -ItemType Directory -Force -Path $BundleDir | Out-Null
$manifest = @("Flash bundle from Docker volume: $(Get-Date -Format o)", "volume=$DockerVolume", "")

foreach ($kv in $map.GetEnumerator() | Sort-Object Name) {
    $dest = Join-Path $BundleDir $kv.Key
    $src = $kv.Value
    $name = $kv.Key
    docker run --rm -v "${DockerVolume}:/app" -v "${BundleDir}:/out" esp32linuxbase `
        bash -c "test -f '$src' && cp '$src' '/out/$name' || exit 1"
    if ($LASTEXITCODE -ne 0) { Write-Error "Missing $name at $src" }
    $hash = (Get-FileHash $dest -Algorithm SHA256).Hash
    $size = (Get-Item $dest).Length
    $manifest += "$($kv.Key)`t$size`t$hash"
    $manifest += "  source: $($kv.Value)"
    Write-Host "OK $($kv.Key) ($size bytes)"
}

if (Test-Path $CmdlineRef) {
    Copy-Item $CmdlineRef (Join-Path $BundleDir "cmdline.reference") -Force
    $manifest += ""
    $manifest += "cmdline.reference = intended /etc/cmdline for USB CDC console"
}

$manifest | Set-Content (Join-Path $BundleDir "MANIFEST.txt") -Encoding utf8
Write-Host ""
Write-Host "Bundle ready: $BundleDir"
Write-Host "Badge not flashed. When ready: flash-stage1 then flash-stage2."
