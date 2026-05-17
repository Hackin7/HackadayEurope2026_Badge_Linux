# USB CDC console (Phase 1)

## Target cmdline

Stored in [`../linux-etc/cmdline`](../linux-etc/cmdline):

```text
earlycon=esp32s3acm,mmio32,0x60038000 console=ttyGS3 debug rw root=mtd:rootfs no_hash_pointers
```

Kernel **6.6+** (this build uses 6.11) usually needs **`console=ttyGS3`**. If the terminal is blank, try `ttyACM0` or `ttyACM1`, then rebuild/reflash `etc.jffs2`:

```powershell
.\scripts\build-etc-jffs2.ps1
.\scripts\flash-etc-only.ps1 -Port COM13
```

## Windows terminal

1. Plug badge USB (data port).
2. Note COM port in Device Manager (backup used **COM11**).
3. PuTTY or Windows Terminal: **115200 8N1**, no flow control.
4. Only one program may hold the COM port.

## After Linux is flashed

You should see early boot text, then a BusyBox login prompt on the same port.

## Rollback

```powershell
.\restore-stock.ps1 -Port COM11
```
