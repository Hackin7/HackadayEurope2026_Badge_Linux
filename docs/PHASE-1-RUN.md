# Phase 1 — WSL/Docker build → Windows flash-bundle → PowerShell flash

Communicator badge = **16 MB flash**, **8 MB PSRAM** → always **`box3.conf`**.

**Badge-specific kernel/DTS:** see [`LINUX-BADGE.md`](LINUX-BADGE.md) (based on [supersat's linux branch](https://github.com/supersat/2025-Communicator_Badge/tree/linux/firmware/linux)). **Serial debug:** `.\scripts\read-serial.ps1 -Port COM13 -Reset`.

## Pipeline overview

```text
build-linux-docker.ps1     →  artifacts under esp32-linux-build/build/
collect-flash-bundle.ps1 →  flash-bundle/
flash-stage1-bootloader.ps1 → esptool on COM11 (bootloader stack)
flash-stage2-partitions.ps1 → parttool (WSL+Docker or ESP-IDF Windows)
verify USB CDC shell
```

Sign off in [`PHASE-CHECKPOINTS.md`](PHASE-CHECKPOINTS.md) before Phase 2.

---

## 1. Build (no USB)

From `badgehacking`:

```powershell
.\scripts\build-linux-docker.ps1
```

Or WSL:

```bash
./scripts/build-linux-docker.sh
```

Uses `rebuild-esp32s3-linux-wifi-buildonly.sh -c box3.conf` (~35+ minutes first run).

---

## 2. Collect binaries

```powershell
.\scripts\collect-flash-bundle.ps1
```

Creates [`flash-bundle/`](../flash-bundle/) with:

| File | Role |
|------|------|
| `bootloader.bin` | Stage 1 @ 0x0 |
| `partition-table.bin` | Stage 1 @ 0x8000 |
| `network_adapter.bin` | Stage 1 @ 0x10000 |
| `xipImage` | Linux kernel partition |
| `rootfs.cramfs` | Root filesystem |
| `etc.jffs2` | `/etc` (cmdline, WiFi) |
| `cmdline.reference` | Intended USB CDC cmdline |
| `MANIFEST.txt` | Sizes + SHA256 |

---

## 3. Flash stage 1 (Windows esptool)

Badge on USB. Close other apps using the COM port.

```powershell
.\scripts\flash-stage1-bootloader.ps1 -Port COM11
```

If download fails: hold **GPIO0**, tap **reset**, release GPIO0, retry.

---

## 4. Flash stage 2 (parttool — kernel / rootfs / etc)

`parttool.py` needs ESP-IDF (not plain esptool).

### Option A — WSL + usbipd + Docker (recommended)

Admin PowerShell:

```powershell
usbipd list
usbipd bind --busid <BUSID>
usbipd attach --wsl --busid <BUSID>
```

WSL: `ls /dev/ttyACM*` (note device name).

```powershell
.\scripts\flash-stage2-partitions.ps1 -Port COM11 -WslDevice /dev/ttyACM0
```

Follow prompts (download mode between partitions if needed).

### Option B — ESP-IDF on Windows

Open **ESP-IDF PowerShell**, then:

```powershell
cd badgehacking
.\scripts\flash-stage2-partitions.ps1 -Port COM11 -UseIdfWindows
```

### Manual WSL

```bash
cd /mnt/c/Users/.../hackadayeurope/badgehacking/scripts
ESP32_DEVICE=/dev/ttyACM0 ./flash-stage2-wsl.sh
```

---

## 5. USB CDC console

See [`usb-cdc-console.md`](usb-cdc-console.md).

Target cmdline ([`linux-etc/cmdline`](../linux-etc/cmdline)):

```text
earlycon=esp32s3acm,mmio32,0x60038000 console=ttyACM1 debug rw root=mtd:rootfs no_hash_pointers
```

Try `ttyACM0` if the terminal is blank. PuTTY / Windows Terminal: **COM11**, **115200 8N1**.

Verify: boot text, login prompt, `uname -a`.

---

## Rollback

```powershell
.\restore-stock.ps1 -Port COM11
```

---

## Incremental rebuilds

Edit `esp32s3-linux/settings.cfg`:

```ini
keep_toolchain=y
keep_rootfs=y
keep_buildroot=y
keep_bootloader=y
keep_etc=y
```

Then re-run build → collect → re-flash only what changed.
