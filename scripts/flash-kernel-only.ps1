# Flash only xipImage (linux partition @ 0x120000).
param(
    [string]$Port = "COM13",
    [int]$Baud = 921600,
    [string]$BundleDir = ""
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
if (-not $BundleDir) { $BundleDir = Join-Path $BadgeHacking "flash-bundle" }
$img = Join-Path $BundleDir "xipImage"
if (-not (Test-Path $img)) { Write-Error "Missing $img" }

Write-Host "Flashing xipImage at 0x120000 to $Port"
& esptool --chip esp32s3 --port $Port -b $Baud `
    --before default_reset --after hard_reset write_flash `
    --flash_mode dio --flash_size 16MB --flash_freq 80m `
    0x120000 $img
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "Kernel flash OK."
