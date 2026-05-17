# Flash bootloader, partition table, and network adapter (stage 1) via esptool on Windows.
param(
    [string]$Port = "COM11",
    [int]$Baud = 921600,
    [string]$BundleDir = ""
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
if (-not $BundleDir) { $BundleDir = Join-Path $BadgeHacking "flash-bundle" }

$files = @(
    @{ Offset = "0x0";     File = "bootloader.bin" },
    @{ Offset = "0x8000";  File = "partition-table.bin" },
    @{ Offset = "0x10000"; File = "network_adapter.bin" }
)

foreach ($f in $files) {
    $path = Join-Path $BundleDir $f.File
    if (-not (Test-Path $path)) {
        Write-Error "Missing $path - run collect-flash-bundle.ps1 first."
    }
}

Write-Host "Flashing stage 1 to $Port (bootloader + partition table + network adapter)"
Write-Host "If download fails: hold GPIO0 (boot), press reset, release GPIO0."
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
foreach ($f in $files) {
    $args += $f.Offset
    $args += (Join-Path $BundleDir $f.File)
}

& esptool @args
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host ('Stage 1 OK. Next: flash-stage2-esptool.ps1 or flash-stage2-partitions.ps1 -Port ' + $Port)
