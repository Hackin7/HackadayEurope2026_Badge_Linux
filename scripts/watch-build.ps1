# Tail Phase 1 Docker build logs
$base = Split-Path $PSScriptRoot -Parent
Get-Content "$base\logs\build-linux-stderr.log" -Wait -Tail 30
