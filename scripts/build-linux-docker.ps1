# Build Linux in Docker (no USB). Uses a case-sensitive Docker volume (required by crosstool-ng on Windows hosts).
param(
    [string]$DockerVolume = "esp32s3linux-build",
    [switch]$SyncOnly,
    [switch]$Resume,
    [switch]$Detach
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
$LinuxDir = Join-Path $BadgeHacking "esp32s3-linux"
$BuildDir = Join-Path $LinuxDir "esp32-linux-build"

if (-not (Test-Path $BuildDir)) {
    Write-Error "Missing esp32-linux-build. Clone esp32s3-linux first."
}

Get-ChildItem "$BuildDir\*.sh" -ErrorAction SilentlyContinue | ForEach-Object {
    $c = [IO.File]::ReadAllText($_.FullName) -replace "`r`n", "`n"
    [IO.File]::WriteAllText($_.FullName, $c)
}

if (-not (docker image inspect esp32linuxbase 2>$null)) {
    Write-Host "Building esp32linuxbase..."
    docker build --build-arg DOCKER_USER=builder --build-arg DOCKER_USERID=1000 -t esp32linuxbase $LinuxDir
}

docker volume create $DockerVolume | Out-Null
$src = $BuildDir -replace '\\', '/'
$envFile = (Join-Path $LinuxDir "settings.cfg") -replace '\\', '/'

if ($SyncOnly) {
    & "$PSScriptRoot\sync-build-from-volume.ps1" -Volume $DockerVolume
    exit $LASTEXITCODE
}

Write-Host "Build in Docker volume '$DockerVolume' (case-sensitive ext4). First run ~35+ min."
Write-Host "Logs: docker logs -f esp32s3linux-build  (if named container used)"

docker rm -f esp32s3linux-build 2>$null | Out-Null
if ($LASTEXITCODE -gt 1) { $global:LASTEXITCODE = 0 }
$logsDir = Join-Path $BadgeHacking "logs"
New-Item -ItemType Directory -Force -Path $logsDir | Out-Null
$logFile = Join-Path $logsDir ("build-docker-{0:yyyyMMdd-HHmmss}.log" -f (Get-Date))

$seed = if ($Resume) {
@"
      cp /src/*.sh /src/*.conf /app/ 2>/dev/null || true
      sed -i 's/\r$//' /app/*.sh /app/*.conf 2>/dev/null || true
      chown -R builder:builder /app
"@
} else {
@"
      rm -rf /app/*
      cp /src/*.sh /src/*.conf /app/ 2>/dev/null || true
      sed -i 's/\r$//' /app/*.sh /app/*.conf
      chown -R builder:builder /app
"@
}

$inner = "$seed`n      su -s /bin/bash builder -c '/bin/bash /app/rebuild-esp32s3-linux-wifi-buildonly.sh -c box3.conf'"
if ($Detach) {
    Write-Host "Detached build starting (Resume=$Resume). Log via: docker logs -f esp32s3linux-build"
    docker run -d --name esp32s3linux-build --user 0 --network host `
        -v "${DockerVolume}:/app" -v "${src}:/src:ro" --env-file "$envFile" `
        esp32linuxbase bash -ec $inner | Out-Null
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Start-Job -ScriptBlock {
        param($n, $lf)
        docker logs -f $n 2>&1 | Tee-Object -FilePath $lf
    } -ArgumentList "esp32s3linux-build", $logFile | Out-Null
} else {
    docker run --rm --name esp32s3linux-build --user 0 --network host `
        -v "${DockerVolume}:/app" -v "${src}:/src:ro" --env-file "$envFile" `
        esp32linuxbase bash -ec $inner 2>&1 | Tee-Object -FilePath $logFile
}

if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

& "$PSScriptRoot\sync-build-from-volume.ps1" -Volume $DockerVolume
Write-Host "Build complete. Run: .\scripts\collect-flash-bundle.ps1"
