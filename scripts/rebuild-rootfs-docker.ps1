# Rebuild rootfs.cramfs with evtest + badge inittab overlay.
param(
    [string]$DockerVolume = "esp32s3linux-build",
    [switch]$Detach
)
$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path $PSScriptRoot -Parent
. "$PSScriptRoot\badge-docker-patch-mounts.ps1" -RepoRoot $RepoRoot
Convert-ShellScriptToLf (Join-Path $PSScriptRoot "rebuild-rootfs-docker.sh")
Convert-ShellScriptToLf (Join-Path $PSScriptRoot "apply-badge-linux.sh")

$sh = (Join-Path $PSScriptRoot "rebuild-rootfs-docker.sh") -replace '\\', '/'
$dockerArgs = @(
    "--user", "1000:1000", "--network", "host",
    "-v", "${DockerVolume}:/app"
) + $BadgePatchMounts + @(
    "-v", "${sh}:/rebuild-rootfs.sh:ro",
    "esp32linuxbase", "/bin/bash", "/rebuild-rootfs.sh"
)

if ($Detach) {
    docker rm -f esp32s3linux-rootfs 2>$null | Out-Null
    docker run -d --name esp32s3linux-rootfs @dockerArgs | Out-Null
    Write-Host "Rootfs rebuild started. Watch: docker logs -f esp32s3linux-rootfs"
    exit 0
}

docker run --rm @dockerArgs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "OK. Rebuild etc: .\scripts\build-etc-jffs2.ps1"
