# Flash linux / rootfs / etc via esptool write_flash (Windows, no parttool/WSL).
param(
    [string]$Port = "COM13",
    [int]$Baud = 921600,
    [string]$BundleDir = ""
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
if (-not $BundleDir) { $BundleDir = Join-Path $BadgeHacking "flash-bundle" }

$images = @(
    @{ Offset = "0x120000"; File = "xipImage" },
    @{ Offset = "0x600000"; File = "rootfs.cramfs" },
    @{ Offset = "0xB0000";  File = "etc.jffs2" }
)

foreach ($img in $images) {
    $path = Join-Path $BundleDir $img.File
    if (-not (Test-Path $path)) { Write-Error "Missing $path" }
}

Write-Host "Flashing stage 2 to $Port (kernel, rootfs, etc)"
Write-Host "If download fails: GPIO0 + reset, then retry."
Write-Host ""

$args = @(
    "--chip", "esp32s3",
    "--port", $Port,
    "-b", $Baud,
    "--before", "default_reset",
    "--after", "hard_reset",
    "write_flash",
    "--flash_mode", "dio",
    "--flash_size", "16MB",
    "--flash_freq", "80m"
)
foreach ($img in $images) {
    $args += $img.Offset
    $args += (Join-Path $BundleDir $img.File)
}

& esptool @args
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host ""
Write-Host "Stage 2 OK. Open $Port at 115200 for USB CDC Linux console."
