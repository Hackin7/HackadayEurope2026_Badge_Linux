# Flash kernel, rootfs, and /etc via parttool (stage 2). Uses WSL + Docker + usbipd by default.
param(
    [string]$Port = "COM11",
    [string]$WslDevice = "/dev/ttyACM0",
    [string]$BundleDir = "",
    [switch]$UseIdfWindows,
    [switch]$SkipWsl
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
if (-not $BundleDir) { $BundleDir = Join-Path $BadgeHacking "flash-bundle" }

foreach ($f in @("xipImage", "rootfs.cramfs", "etc.jffs2")) {
    if (-not (Test-Path (Join-Path $BundleDir $f))) {
        Write-Error "Missing $f in $BundleDir — run collect-flash-bundle.ps1 first."
    }
}

function Flash-WithIdfWindows {
    $idfPath = $env:IDF_PATH
    if (-not $idfPath) {
        Write-Error "IDF_PATH not set. Open ESP-IDF PowerShell or install ESP-IDF for Windows."
    }
    $parttool = Join-Path $idfPath "components\partition_table\parttool.py"
    if (-not (Test-Path $parttool)) {
        Write-Error "parttool.py not found under IDF_PATH"
    }
    $py = if ($env:IDF_PYTHON_ENV_PATH) {
        Join-Path $env:IDF_PYTHON_ENV_PATH "Scripts\python.exe"
    } else { "python" }

    $images = @(
        @{ Name = "linux";  File = "xipImage" },
        @{ Name = "rootfs"; File = "rootfs.cramfs" },
        @{ Name = "etc";    File = "etc.jffs2" }
    )
    foreach ($img in $images) {
        Write-Host "=== $($img.Name) ==="
        Write-Host "If needed: GPIO0 + reset for download mode, then press Enter"
        Read-Host
        & $py $parttool -p $Port write_partition --partition-name $img.Name `
            --input (Join-Path $BundleDir $img.File)
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
}

if ($UseIdfWindows) {
    Write-Host "Flashing via ESP-IDF on Windows (parttool.py) port $Port"
    Flash-WithIdfWindows
    Write-Host "Stage 2 OK. Open $Port for USB CDC console (115200)."
    exit 0
}

if ($SkipWsl) {
    Write-Host @"
Run stage 2 manually in WSL after usbipd:

  usbipd list
  usbipd bind --busid <BUSID>
  usbipd attach --wsl --busid <BUSID>
  # in WSL:
  export ESP32_DEVICE=$WslDevice
  ./scripts/flash-stage2-wsl.sh
"@
    exit 0
}

$wslSh = Join-Path $PSScriptRoot "flash-stage2-wsl.sh"
if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) {
    Write-Error "WSL not found. Use -UseIdfWindows with ESP-IDF PowerShell, or -SkipWsl for instructions."
}

Write-Host @"
Stage 2 requires parttool.py (ESP-IDF) with serial in WSL.

1. Admin PowerShell — attach badge USB to WSL:
     usbipd list
     usbipd bind --busid <BUSID>
     usbipd attach --wsl --busid <BUSID>

2. In WSL, confirm device exists: ls $WslDevice

3. This script will run flash-stage2-wsl.sh (interactive prompts between partitions).

Alternative: flash-stage2-partitions.ps1 -UseIdfWindows  (ESP-IDF PowerShell, COM on Windows)
"@

$winPath = $BadgeHacking -replace '\\', '/'
if ($winPath -match '^([A-Za-z]):(.*)$') {
    $wslPath = "/mnt/$($Matches[1].ToLower())$($Matches[2])"
} else {
    $wslPath = $winPath
}

$resp = Read-Host "Continue with WSL flash now? [y/N]"
if ($resp -notmatch '^[yY]') {
    Write-Host "Aborted. Run when ready:"
    Write-Host "  wsl -e bash -c 'cd $wslPath/scripts && ESP32_DEVICE=$WslDevice ./flash-stage2-wsl.sh'"
    exit 0
}

wsl -e bash -c "cd '$wslPath/scripts' && sed -i 's/\r$//' flash-stage2-wsl.sh && chmod +x flash-stage2-wsl.sh && ESP32_DEVICE='$WslDevice' ./flash-stage2-wsl.sh"
exit $LASTEXITCODE
