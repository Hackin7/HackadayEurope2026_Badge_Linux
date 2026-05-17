# Shared Docker -v mounts for badge linux/ patches (dot-source from other scripts).
param([string]$RepoRoot = "")
if (-not $RepoRoot) { $RepoRoot = Split-Path $PSScriptRoot -Parent }
$win = $RepoRoot -replace '\\', '/'
$script:BadgePatchMounts = @(
    "-v", "$win/linux/kernel/linux_defconfig:/patch/linux_defconfig:ro",
    "-v", "$win/linux/dts/hackaday-sc09.dts:/patch/hackaday-sc09.dts:ro",
    "-v", "$win/linux/firmware/er-tft2.79-1.bin:/patch/er-tft2.79-1.bin:ro",
    "-v", "$win/linux/patches/panel-mipi-dbi.c:/patch/panel-mipi-dbi.c:ro",
    "-v", "$win/linux/buildroot.fragment:/patch/buildroot.fragment:ro",
    "-v", "$win/rootfs_overlay:/patch/rootfs_overlay:ro",
    "-v", "$win/scripts/apply-badge-linux.sh:/apply-badge-linux.sh:ro"
)

function Convert-ShellScriptToLf {
    param([string]$Path)
    $c = [IO.File]::ReadAllText($Path) -replace "`r`n", "`n"
    [IO.File]::WriteAllText($Path, $c)
}
