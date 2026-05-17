# Phase 2: stage1 + kernel + rootfs in Docker (requires existing esp32s3linux-build volume).
param(
    [string]$DockerVolume = "esp32s3linux-build"
)
$ErrorActionPreference = "Stop"
$here = $PSScriptRoot
Write-Host "=== Stage 1: network_adapter + bootloader ==="
& "$here\rebuild-stage1-docker.ps1" -DockerVolume $DockerVolume
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "=== Kernel: xipImage ==="
& "$here\rebuild-kernel-docker.ps1" -DockerVolume $DockerVolume
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "=== Rootfs: cramfs + overlay ==="
& "$here\rebuild-rootfs-docker.ps1" -DockerVolume $DockerVolume
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "=== etc.jffs2 (cmdline) ==="
& "$here\build-etc-jffs2.ps1" -DockerVolume $DockerVolume
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& "$here\collect-flash-bundle-from-volume.ps1" -DockerVolume $DockerVolume
Write-Host ""
Write-Host "Flash: flash-stage1-bootloader.ps1, flash-stage2-esptool.ps1 -Port COM13"
