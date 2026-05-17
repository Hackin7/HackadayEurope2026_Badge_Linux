# Rebuild Linux kernel (xipImage) with badge DTS, defconfig, and panel firmware.
param(
    [string]$DockerVolume = "esp32s3linux-build",
    [switch]$Detach
)
$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path $PSScriptRoot -Parent
. "$PSScriptRoot\badge-docker-patch-mounts.ps1" -RepoRoot $RepoRoot
Convert-ShellScriptToLf (Join-Path $PSScriptRoot "rebuild-kernel-docker.sh")
Convert-ShellScriptToLf (Join-Path $PSScriptRoot "apply-badge-linux.sh")

$sh = (Join-Path $PSScriptRoot "rebuild-kernel-docker.sh") -replace '\\', '/'
$dockerArgs = @(
    "--user", "1000:1000", "--network", "host",
    "-v", "${DockerVolume}:/app"
) + $BadgePatchMounts + @(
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
