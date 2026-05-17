# Phase 2 — LCD console + keyboard

Prerequisite: Phase 1 USB login works. See [PHASE-1-RUN.md](PHASE-1-RUN.md).

## What changed

| Area | Change |
|------|--------|
| [hackaday-sc09.dts](../linux/dts/hackaday-sc09.dts) | `gpio-backlight` on GPIO2; panel `backlight` phandle |
| [linux_defconfig](../linux/kernel/linux_defconfig) | Panel firmware, VT console, INPUT/TCA8418 |
| [linux-etc/cmdline](../linux-etc/cmdline) | `console=ttyGS3,tty0` (no `fbcon=rotate` — rotation is in DTS only) |
| Panel | Native 142×428, `rotation = 90` → 428×142 landscape framebuffer |
| [rootfs_overlay](../rootfs_overlay/) | `getty` on `ttyGS3` and `tty0` |
| Buildroot | `evtest`, `libevdev` via [buildroot.fragment](../linux/buildroot.fragment) |

## Build (Docker volume must exist from Phase 0/1)

```powershell
cd linux-on-badge
.\scripts\rebuild-phase2-docker.ps1
```

Or step by step:

```powershell
.\scripts\rebuild-stage1-docker.ps1
.\scripts\rebuild-kernel-docker.ps1
.\scripts\rebuild-rootfs-docker.ps1
.\scripts\build-etc-jffs2.ps1
.\scripts\collect-flash-bundle-from-volume.ps1
```

## Flash

```powershell
.\scripts\flash-stage1-bootloader.ps1 -Port COM13
.\scripts\flash-stage2-esptool.ps1 -Port COM13
```

## Verify on device (USB shell)

```sh
ls -l /dev/fb0 /dev/input/event*
dmesg | grep -iE 'drm|fb|panel|backlight|tca8418'
evtest    # pick TCA8418 event device; press keys
```

Pass: boot text on LCD, login on USB and LCD, keys produce characters in shell (or show in `evtest` first).

### Display orientation troubleshooting

If the image is still wrong after flash:

- **Portrait / garbled text:** do not use `fbcon=rotate` in cmdline (DRM rotation is enough).
- **Still not landscape:** in `hackaday-sc09.dts` try `hactive=428`, `vactive=142`, `rotation=0` instead of 142/428/90.
- **Upside down:** try `rotation=270` with `hactive=142`, `vactive=428`.

## Rollback

`.\restore-stock.ps1 -Port COM13` (stock image in `../backup/`).
