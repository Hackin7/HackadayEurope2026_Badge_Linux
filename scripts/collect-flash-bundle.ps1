# Collect ESP32-S3 Linux flash artifacts into flash-bundle/ for Windows flashing.
param(
    [string]$BuildRoot = "",
    [string]$BuildrootConfig = "esp32s3_box3"
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
if (-not $BuildRoot) {
    $BuildRoot = Join-Path $BadgeHacking "esp32s3-linux\esp32-linux-build\build"
}
$BundleDir = Join-Path $BadgeHacking "flash-bundle"
$CmdlineRef = Join-Path $BadgeHacking "linux-etc\cmdline"

function Find-FirstFile {
    param([string]$Root, [string[]]$Patterns)
    foreach ($p in $Patterns) {
        $hits = Get-ChildItem -Path $Root -Filter $p -Recurse -File -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -match 'network_adapter\\build' } |
            Select-Object -First 1
        if ($hits) { return $hits.FullName }
    }
    return $null
}

$brImages = Join-Path $BuildRoot "build-buildroot-$BuildrootConfig\images"
$required = @{
    "xipImage"            = Join-Path $brImages "xipImage"
    "rootfs.cramfs"       = Join-Path $brImages "rootfs.cramfs"
    "etc.jffs2"           = Join-Path $brImages "etc.jffs2"
}

$espBuild = Join-Path $BuildRoot "esp-hosted"
$bootloader = Find-FirstFile $espBuild @("bootloader.bin")
$partTable = Find-FirstFile $espBuild @("partition-table.bin")
$netAdapter = Find-FirstFile $espBuild @("network_adapter.bin")

if (-not $bootloader) {
    $bootloader = Get-ChildItem -Path $espBuild -Filter "bootloader.bin" -Recurse -File -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $partTable) {
    $partTable = Get-ChildItem -Path $espBuild -Filter "partition-table.bin" -Recurse -File -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $netAdapter) {
    $netAdapter = Get-ChildItem -Path $espBuild -Filter "network_adapter.bin" -Recurse -File -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
}

$required["bootloader.bin"] = $bootloader
$required["partition-table.bin"] = $partTable
$required["network_adapter.bin"] = $netAdapter

$missing = @()
foreach ($kv in $required.GetEnumerator()) {
    if (-not $kv.Value -or -not (Test-Path $kv.Value)) {
        $missing += $kv.Key
    }
}
if ($missing.Count -gt 0) {
    Write-Error "Build not complete. Missing: $($missing -join ', '). Run build-linux-docker.ps1 first."
}

New-Item -ItemType Directory -Force -Path $BundleDir | Out-Null
$manifest = @()
$manifest += "Flash bundle collected: $(Get-Date -Format o)"
$manifest += "BUILDROOT_CONFIG=$BuildrootConfig"
$manifest += ""

foreach ($kv in $required.GetEnumerator() | Sort-Object Name) {
    $dest = Join-Path $BundleDir $kv.Key
    Copy-Item -Path $kv.Value -Destination $dest -Force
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
Write-Host "Next: .\scripts\flash-stage1-bootloader.ps1 -Port COM11"
