#!/bin/bash
set -eu
MKFS=/app/build/build-buildroot-esp32s3_box3/host/sbin/mkfs.jffs2
ETC_SRC=/app/build/build-buildroot-esp32s3_box3/target/etc
test -x "$MKFS" || { echo "Run Linux build first (mkfs.jffs2 missing)"; exit 1; }
test -d "$ETC_SRC" || { echo "Missing buildroot target/etc"; exit 1; }
rm -rf /tmp/etctree
cp -a "$ETC_SRC" /tmp/etctree
cp /linux-etc/cmdline /tmp/etctree/cmdline
chmod 644 /tmp/etctree/cmdline
"$MKFS" -e 0x10000 --with-xattr -l -d /tmp/etctree -o /out/etc.jffs2
echo "Built /out/etc.jffs2 with cmdline:"
cat /linux-etc/cmdline
