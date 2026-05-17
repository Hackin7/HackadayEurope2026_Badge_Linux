# Hackaday Communicator — Linux on badge

Run Linux on the ESP32-S3 Communicator badge (16 MB flash, 8 MB PSRAM) using [esp32s3-linux](https://github.com/hpsaturn/esp32s3-linux) with badge-specific device tree and scripts.

## Quick start

1. Build in Docker: `.\scripts\build-linux-docker.ps1`
2. Collect flash artifacts: `.\scripts\collect-flash-bundle-from-volume.ps1`
3. Flash (COM port = badge USB):  
   - Stage 1: `.\scripts\flash-stage1-bootloader.ps1 -Port COM13`  
   - Stage 2: `.\scripts\flash-stage2-esptool.ps1 -Port COM13`

Pre-built binaries (if present) live in [`flash-bundle/`](flash-bundle/) — see `MANIFEST.txt` for offsets and SHA256.

**Phase 2** (LCD console + keyboard): [`docs/PHASE-2-RUN.md`](docs/PHASE-2-RUN.md) — `.\scripts\rebuild-phase2-docker.ps1`

## Docs

- [`docs/LINUX-BADGE.md`](docs/LINUX-BADGE.md) — main runbook  
- [`docs/usb-cdc-console.md`](docs/usb-cdc-console.md) — USB CDC console  
- [`docs/PHASE-1-RUN.md`](docs/PHASE-1-RUN.md) — Phase 1 checklist  

## Badge-specific sources

| Path | Role |
|------|------|
| `linux/dts/hackaday-sc09.dts` | Device tree (keyboard, LCD, SX1262, PSRAM) |
| `linux/kernel/linux_defconfig` | Kernel config + builtin DTB |
| `linux-etc/cmdline` | `/etc/cmdline` (USB CDC console) |
| `scripts/` | Build, collect, flash, serial helpers |

## Rollback

```powershell
.\restore-stock.ps1 -Port COM13
```

Requires `../backup/badge-flash-*.bin` next to this repo (not in git).
