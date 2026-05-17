# Read badge serial directly (ESP loader + Linux earlycon on USB CDC / UART).
param(
    [string]$Port = "COM13",
    [int]$Baud = 115200,
    [int]$Seconds = 30,
    [switch]$Reset,
    [string]$LogFile = ""
)
$ErrorActionPreference = "Stop"
$BadgeHacking = Split-Path $PSScriptRoot -Parent
if (-not $LogFile) {
    $ts = Get-Date -Format "yyyyMMdd-HHmmss"
    $LogFile = Join-Path $BadgeHacking "logs\serial\boot-$ts.log"
}
New-Item -ItemType Directory -Force -Path (Split-Path $LogFile) | Out-Null

$py = @"
import serial, sys, time
port = sys.argv[1]
baud = int(sys.argv[2])
seconds = float(sys.argv[3])
reset = sys.argv[4] == '1'
log_path = sys.argv[5]
ser = serial.Serial(port, baud, timeout=0.2)
if reset:
    ser.dtr = False
    ser.rts = True
    time.sleep(0.05)
    ser.rts = False
    time.sleep(0.15)
end = time.time() + seconds
out = open(log_path, 'wb')
try:
    while time.time() < end:
        data = ser.read(8192)
        if data:
            sys.stdout.buffer.write(data)
            sys.stdout.flush()
            out.write(data)
finally:
    out.close()
    ser.close()
print(f'\n--- saved {log_path} ---', file=sys.stderr)
"@
$tmp = Join-Path $env:TEMP "badge-read-serial.py"
Set-Content -Path $tmp -Value $py -Encoding utf8
Write-Host "Port $Port @ $Baud for ${Seconds}s (reset=$Reset). Log: $LogFile"
Write-Host "Close PuTTY/other tools using $Port first."
py -3 $tmp $Port $Baud $Seconds $(if ($Reset) { '1' } else { '0' }) $LogFile
