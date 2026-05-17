# Phase 0 — ready for your check

## Done automatically

| Item | Status |
|------|--------|
| `esp32s3-linux` cloned (submodule `esp32-linux-build` @ c5cfe99) | OK |
| Docker image `esp32linuxbase` (UID 1000) | OK |
| `esp32s3-linux/settings.cfg` | copied from default |
| `linux-etc/cmdline` | CDC console lines ready |
| Stock backup `backup/badge-flash-20260516-130147.bin` | 16,777,216 bytes |
| `restore-stock.ps1` | COM11 default |
| `docs/PHASE-CHECKPOINTS.md` | phase gates |

## Badge flash profile for Phase 1

Communicator badge = **16 MB flash, 8 MB octal PSRAM**. Use **`box3.conf`**, not the default `devkit-c1-8m` (8 MB).

## Your checklist

Open [`PHASE-CHECKPOINTS.md`](PHASE-CHECKPOINTS.md) and check Phase 0 boxes when satisfied.

## Next: Phase 1

Full pipeline: [`PHASE-1-RUN.md`](PHASE-1-RUN.md)

```powershell
.\scripts\build-linux-docker.ps1      # build only, no USB
.\scripts\collect-flash-bundle.ps1    # → flash-bundle/
.\scripts\flash-stage1-bootloader.ps1 -Port COM11
.\scripts\flash-stage2-partitions.ps1 -Port COM11
```

After Phase 1 works on USB CDC, sign off in `PHASE-CHECKPOINTS.md` before any Phase 2 work.
