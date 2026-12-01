#!/usr/bin/env bash
# Example raw-image writer with basic target checks.
# Usage: sudo ./flash-image.sh IMAGE TARGET_BLOCK_DEVICE
# Optional safety checks:
#   EXPECTED_SIZE=bytes EXPECTED_SERIAL=serial sudo -E ./flash-image.sh IMAGE TARGET

set -euo pipefail

fail() {
    echo "flash_failed: $*" >&2
    exit 1
}

if [[ $# -ne 2 ]]; then
    echo "usage: $0 IMAGE TARGET_BLOCK_DEVICE" >&2
    exit 2
fi

IMAGE=$1
TARGET=$2

[[ -r "$IMAGE" ]] || fail "image is missing or unreadable: $IMAGE"
[[ -b "$TARGET" ]] || fail "target is not a block device: $TARGET"

if lsblk -n -o MOUNTPOINTS "$TARGET" 2>/dev/null | grep -q '[^[:space:]]'; then
    fail "target or one of its partitions is mounted"
fi

size=$(lsblk -b -n -o SIZE "$TARGET" 2>/dev/null | head -n 1)
serial=$(udevadm info --query=property --name="$TARGET" 2>/dev/null | sed -n 's/^ID_SERIAL_SHORT=//p' | head -n 1)
model=$(lsblk -n -o MODEL "$TARGET" 2>/dev/null | head -n 1 | sed 's/[[:space:]]*$//')

[[ -n "$size" ]] || fail "could not determine target size"

if [[ -n "${EXPECTED_SIZE:-}" && "$size" != "$EXPECTED_SIZE" ]]; then
    fail "unexpected target size: got $size, expected $EXPECTED_SIZE"
fi

if [[ -n "${EXPECTED_SERIAL:-}" && "$serial" != "$EXPECTED_SERIAL" ]]; then
    fail "unexpected target serial: got ${serial:-unknown}, expected $EXPECTED_SERIAL"
fi

echo "image:  $IMAGE"
echo "target: $TARGET"
echo "size:   $size bytes"
echo "model:  ${model:-unknown}"
echo "serial: ${serial:-unknown}"
echo
lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS "$TARGET" || true
echo

read -r -p "Type ERASE to overwrite $TARGET: " answer
[[ "$answer" == "ERASE" ]] || fail "operation cancelled"

dd if="$IMAGE" of="$TARGET" bs=4M conv=fsync status=progress
sync

if command -v partprobe >/dev/null 2>&1; then
    partprobe "$TARGET" 2>/dev/null || true
fi

if command -v udevadm >/dev/null 2>&1; then
    udevadm settle 2>/dev/null || true
fi

echo "flash_complete"
