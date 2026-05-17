# Badge Linux — phase checkpoints

Work stops after each phase until **you** verify and check the box below.

## Phase 0 — Prep (build environment)

- [ ] `esp32s3-linux` cloned with submodules
- [ ] Docker image `esp32linuxbase` built
- [ ] `settings.cfg` present (defaults for first build)
- [ ] `linux-etc/cmdline` ready for CDC console
- [ ] Stock backup exists: `backup/badge-flash-20260516-130147.bin`

**Your sign-off (date / notes):**

---

## Phase 1 — Linux on USB CDC

- [ ] `build-linux-docker.ps1` finished (build-only, no flash in Docker)
- [ ] `collect-flash-bundle.ps1` produced `flash-bundle/`
- [ ] `flash-stage1-bootloader.ps1` OK
- [ ] `flash-stage2-partitions.ps1` OK (linux + rootfs + etc)
- [ ] COM port opens (Device Manager)
- [ ] Kernel `earlycon` visible on serial
- [ ] Login shell works on **USB CDC only** (not SSH-only)
- [ ] `uname -a` and basic commands OK

**Your sign-off (date / notes):**

---

## Phase 2 — LCD + keyboard (only after Phase 1 signed off)

Implementation + Docker build complete (2026-05-17): see [PHASE-2-RUN.md](PHASE-2-RUN.md). Flash bundle collected.

- [ ] `flash-stage1-bootloader.ps1` + `flash-stage2-esptool.ps1` on badge
- [ ] Display shows Linux boot text / login (backlight on)
- [ ] `evtest` shows TCA8418 key events
- [ ] Keyboard input works in shell on USB and/or LCD

**Your sign-off (date / notes):**

---

## Phase 3 — MicroPython dual-boot (only after Phase 2 signed off; optional)

- [ ] Not started until you explicitly request it

**Your sign-off (date / notes):**
