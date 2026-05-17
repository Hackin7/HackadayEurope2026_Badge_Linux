# Restore stock Communicator badge firmware from full-flash backup.
param(
    [string]$Port = "COM11",
    [string]$Image = "$PSScriptRoot\..\backup\badge-flash-20260516-130147.bin"
)

if (-not (Test-Path $Image)) {
    Write-Error "Backup not found: $Image"
    exit 1
}

Write-Host "Restoring $Image to $Port (erase + write 16MB)..."
esptool --chip esp32s3 --port $Port erase-flash
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
esptool --chip esp32s3 --port $Port --baud 1500000 write-flash 0 $Image
exit $LASTEXITCODE
