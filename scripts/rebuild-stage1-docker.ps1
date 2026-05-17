# Rebuild esp-hosted stage 1 (bootloader + network_adapter) for N16R8 badge.
param(
    [string]$DockerVolume = "esp32s3linux-build",
    [switch]$Detach
)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\badge-docker-patch-mounts.ps1"
Convert-ShellScriptToLf (Join-Path $PSScriptRoot "rebuild-stage1-docker.sh")

$sh = (Join-Path $PSScriptRoot "rebuild-stage1-docker.sh") -replace '\\', '/'
$dockerArgs = @(
    "--user", "1000:1000", "--network", "host",
    "-v", "${DockerVolume}:/app",
    "-v", "${sh}:/rebuild-stage1.sh:ro",
    "esp32linuxbase", "/bin/bash", "/rebuild-stage1.sh"
)

if ($Detach) {
    docker rm -f esp32s3linux-stage1 2>$null | Out-Null
    docker run -d --name esp32s3linux-stage1 @dockerArgs | Out-Null
    Write-Host "Stage 1 rebuild started. Watch: docker logs -f esp32s3linux-stage1"
    exit 0
}

docker run --rm @dockerArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "OK. Run: .\scripts\collect-flash-bundle-from-volume.ps1 then flash-stage1-bootloader.ps1"
