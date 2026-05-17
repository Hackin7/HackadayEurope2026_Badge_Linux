# Rebuild Linux kernel (xipImage) using badge files under linux/dts and linux/kernel.
param(
    [string]$DockerVolume = "esp32s3linux-build",
    [switch]$Detach
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
$envFile = (Join-Path $BadgeHacking "esp32s3-linux\settings.cfg") -replace '\\', '/'
$win = $BadgeHacking -replace '\\', '/'
$sh = (Join-Path $PSScriptRoot "rebuild-kernel-docker.sh") -replace '\\', '/'

# Ensure LF for shell script
$c = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "rebuild-kernel-docker.sh")) -replace "`r`n", "`n"
[IO.File]::WriteAllText((Join-Path $PSScriptRoot "rebuild-kernel-docker.sh"), $c)

$dockerArgs = @(
    "--user", "1000:1000", "--network", "host",
    "-v", "${DockerVolume}:/app",
    "-v", "$win/linux/kernel/linux_defconfig:/patch/linux_defconfig:ro",
    "-v", "$win/linux/dts/hackaday-sc09.dts:/patch/hackaday-sc09.dts:ro",
    "-v", "${sh}:/rebuild-kernel.sh:ro",
    "esp32linuxbase", "/bin/bash", "/rebuild-kernel.sh"
)

if ($Detach) {
    docker rm -f esp32s3linux-kernel 2>$null | Out-Null
    if ($LASTEXITCODE -gt 1) { $global:LASTEXITCODE = 0 }
    docker run -d --name esp32s3linux-kernel @dockerArgs | Out-Null
    Write-Host "Kernel rebuild started. Watch: docker logs -f esp32s3linux-kernel"
    exit 0
}

docker run --rm @dockerArgs
