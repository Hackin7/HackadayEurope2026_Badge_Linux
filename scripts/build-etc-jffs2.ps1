# Build flash-bundle/etc.jffs2 with linux-etc/cmdline (+ stock buildroot /etc files).
param([string]$DockerVolume = "esp32s3linux-build")
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
$win = $BadgeHacking -replace '\\', '/'
$sh = (Join-Path $PSScriptRoot "build-etc-jffs2.sh") -replace '\\', '/'

docker run --rm `
    -v "${DockerVolume}:/app" `
    -v "${win}/linux-etc:/linux-etc:ro" `
    -v "${win}/flash-bundle:/out" `
    -v "${sh}:/build-etc.sh:ro" `
    esp32linuxbase bash /build-etc.sh

if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host "OK: $(Join-Path $BadgeHacking 'flash-bundle\etc.jffs2')"
