# Linux on the Hackaday Communicator Badge

Badge: **ESP32-S3-WROOM-1 N16R8** (16 MB flash, 8 MB octal PSRAM). This tree follows the upstream layout from [supersat/2025-Communicator_Badge `linux` branch](https://github.com/supersat/2025-Communicator_Badge/tree/linux/firmware/linux), adapted to our Docker/buildroot flow ([hpsaturn/esp32s3-linux](https://github.com/hpsaturn/esp32s3-linux) + `box3.conf` partition profile).

## Folder layout

| Path | Purpose |
|------|---------|
| [`linux/dts/hackaday-sc09.dts`](../linux/dts/hackaday-sc09.dts) | Badge device tree (keyboard, NV3007 LCD, LoRa, **8 MB PSRAM @ 0x3d800000**) |
| [`linux/kernel/linux_defconfig`](../linux/kernel/linux_defconfig) | Kernel config (`CONFIG_BUILTIN_DTB_SOURCE="hackaday-sc09"`) |
| [`linux/reference/`](../linux/reference/) | Upstream buildroot defconfig snapshot for comparison |
| [`linux-etc/cmdline`](../linux-etc/cmdline) | `/etc/cmdline` flashed into JFFS2 `etc` partition |
| [`esp32s3-linux/`](../esp32s3-linux/) | Toolchain + buildroot clone (Docker volume `esp32s3linux-build`) |
| [`flash-bundle/`](../flash-bundle/) | Images for Windows `esptool` flash |
| [`scripts/`](../scripts/) | Build, flash, **serial capture** |
| [`logs/serial/`](../logs/serial/) | Saved boot logs |

## Why not `esp32s3-box3.dts`?

`box3.conf` / `esp32s3-box3.dts` targets **ESP-Box-3** (ILI9341 + GT911 on wrong GPIOs). The Communicator badge needs [`hackaday-sc09.dts`](https://github.com/supersat/2025-Communicator_Badge/blob/linux/firmware/linux/hackaday-supercon-09/hackaday-sc09.dts) (TCA8418 keyboard, NV3007 display, SX1262, correct PSRAM size).

## Console / serial debugging (USB CDC)

We use the **same USB cable/COM port** as the ESP loader, but Linux speaks **USB CDC gadget** (not UART `tty0`). Cmdline in [`linux-etc/cmdline`](../linux-etc/cmdline):

```text
earlycon=esp32s3acm,mmio32,0x60038000 console=ttyGS3 debug rw root=mtd:rootfs no_hash_pointers
```

The device tree sets `dr_mode = "peripheral"` on `&usb` so the ACM gadget can enumerate. If the terminal is blank after boot, try `console=ttyACM0` or `ttyACM1` in cmdline, then rebuild/reflash `etc.jffs2` only.

Supersat’s upstream tree defaults to UART (`console=tty0`); we diverge intentionally for one-port USB console.

Capture boot output (close PuTTY first):

```powershell
cd badgehacking
.\scripts\read-serial.ps1 -Port COM13 -Reset -Seconds 45
```

Logs land in `logs/serial/boot-*.log`.

## Build and flash (summary)

1. **Full build** (first time): `.\scripts\build-linux-docker.ps1 -Resume`
2. **Kernel only** (after editing `linux/dts` or `linux/kernel/linux_defconfig`):

   ```powershell
   .\scripts\rebuild-kernel-docker.ps1
   ```

3. **etc partition** (cmdline):

   ```powershell
   .\scripts\build-etc-jffs2.ps1
   .\scripts\flash-etc-only.ps1 -Port COM13
   ```

4. **Flash artifacts**:

   ```powershell
   .\scripts\collect-flash-bundle-from-volume.ps1
   .\scripts\flash-stage1-bootloader.ps1 -Port COM13
   .\scripts\flash-stage2-esptool.ps1 -Port COM13
   # or after kernel-only rebuild:
   .\scripts\flash-kernel-only.ps1 -Port COM13
   ```

5. **Stock restore**: `.\restore-stock.ps1 -Port COM13`

## Phase checkpoints

See [`PHASE-CHECKPOINTS.md`](PHASE-CHECKPOINTS.md), [`PHASE-1-RUN.md`](PHASE-1-RUN.md), and [`PHASE-2-RUN.md`](PHASE-2-RUN.md).

## Phase 2 build (LCD + keyboard)

```powershell
.\scripts\rebuild-phase2-docker.ps1
.\scripts\collect-flash-bundle-from-volume.ps1
.\scripts\flash-stage1-bootloader.ps1 -Port COM13
.\scripts\flash-stage2-esptool.ps1 -Port COM13
```

Cmdline uses dual console: `console=ttyGS3,tty0` with `fbcon=rotate:3` ([`linux-etc/cmdline`](../linux-etc/cmdline)).

## Current status (2026-05-17)

| Component | State |
|-----------|--------|
| Phase 2 build | `rebuild-phase2-docker.ps1` — stage1 + kernel + rootfs + etc |
| Kernel | Backlight DTS, `er-tft2.79-1.bin`, VT console, dual `console=ttyGS3,tty0` |
| Rootfs | `evtest`, `hackaday_badge_overlay` inittab (getty on ttyGS3 + tty0) |
| Flash bundle | [`flash-bundle/`](../flash-bundle/) — flash stage1 + stage2 on COM13 |

**On-badge verification:** follow [PHASE-2-RUN.md](PHASE-2-RUN.md) (LCD text, `evtest`, shell input).

## References

- [supersat — firmware/linux](https://github.com/supersat/2025-Communicator_Badge/tree/linux/firmware/linux) (badge-specific DTS + buildroot-submodule)
- [Hack-a-Day/2025-Communicator_Badge](https://github.com/Hack-a-Day/2025-Communicator_Badge) (stock MicroPython)
- [jcmvbkbc/esp32s3-linux](https://github.com/hpsaturn/esp32s3-linux) / [esp32-linux-build](https://github.com/jcmvbkbc/esp32-linux-build)
