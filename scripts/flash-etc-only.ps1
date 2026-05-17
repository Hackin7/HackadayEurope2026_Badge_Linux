# Flash only the /etc JFFS2 partition (cmdline, network config).
param(
    [string]$Port = "COM13",
    [int]$Baud = 921600,
    [string]$BundleDir = ""
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
if (-not $BundleDir) { $BundleDir = Join-Path $BadgeHacking "flash-bundle" }
$etc = Join-Path $BundleDir "etc.jffs2"
if (-not (Test-Path $etc)) {
    Write-Error "Missing $etc - run build-etc-jffs2.ps1 first."
}

Write-Host "Flashing etc.jffs2 at 0xB0000 to $Port"
& esptool --chip esp32s3 --port $Port -b $Baud `
    --before default_reset --after hard_reset write_flash `
    --flash_mode dio --flash_size 16MB --flash_freq 80m `
    0xB0000 $etc
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host 'etc partition OK.'
