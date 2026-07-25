#!/usr/bin/env bash
set -euo pipefail

MIN_QEMU_VERSION="7.2"

QEMU_VERSION=$(
    qemu-system-riscv64 --version \
    | head -n1 \
    | sed -E 's/^QEMU emulator version ([0-9]+\.[0-9]+)\..*/\1/'
)

if [ "$(echo "$QEMU_VERSION >= $MIN_QEMU_VERSION" | bc)" -eq 0 ]; then
    echo "ERROR: Need qemu version >= $MIN_QEMU_VERSION"
    exit 1
fi