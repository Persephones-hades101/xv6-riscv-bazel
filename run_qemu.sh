#!/usr/bin/env bash
set -euo pipefail
set -x
# ./tools/check_qemu_version.sh
./check-qemu-version 

KERNEL="kernel/kernel"
FS_IMG="fs.img"
CPUS="${CPUS:-3}"


# Create a writable copy of the filesystem image.
TMP_FS_IMG="$(mktemp --suffix=.img)"
cp "$FS_IMG" "$TMP_FS_IMG"

# Clean up on exit.
trap 'rm -f "$TMP_FS_IMG"' EXIT

exec qemu-system-riscv64 \
    -machine virt \
    -bios none \
    -kernel "$KERNEL" \
    -m 128M \
    -smp "$CPUS" \
    -nographic \
    -global virtio-mmio.force-legacy=false \
    -drive file="$TMP_FS_IMG",if=none,format=raw,id=x0 \
    -device virtio-blk-device,drive=x0,bus=virtio-mmio-bus.0