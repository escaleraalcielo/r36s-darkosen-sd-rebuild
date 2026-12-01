#!/usr/bin/env bash
# Linux manual equivalent of the dArkOSen model-selection step for:
#   R36S-V12 2023-08-18 Panel 4
#
# Usage:
#   ./configure-darkosen-panel4.sh BOOT_PARTITION_DEVICE
# Example:
#   ./configure-darkosen-panel4.sh /dev/sdX1
#
# This script expects the unmodified dArkOSen dtb/ selection tree to exist on
# the boot partition. It does not download or install firmware by itself.

set -euo pipefail

DEVICE_NAME='R36S-V12 2023-08-18 Panel 4'

fail() {
    echo "configure_failed: $*" >&2
    exit 1
}

if [[ $# -ne 1 ]]; then
    echo "usage: $0 BOOT_PARTITION_DEVICE" >&2
    exit 2
fi

boot_dev=$1
[[ -b "$boot_dev" ]] || fail "not a block device: $boot_dev"

mountpoint=$(lsblk -n -o MOUNTPOINTS "$boot_dev" 2>/dev/null | awk 'NF{print $1; exit}')
mounted_by_script=0

if [[ -z "$mountpoint" ]]; then
    if ! command -v udisksctl >/dev/null 2>&1; then
        fail "udisksctl is required to mount $boot_dev without root"
    fi
    mount_output=$(udisksctl mount -b "$boot_dev" 2>&1) || fail "could not mount $boot_dev: $mount_output"
    echo "$mount_output"
    mounted_by_script=1
    mountpoint=$(lsblk -n -o MOUNTPOINTS "$boot_dev" 2>/dev/null | awk 'NF{print $1; exit}')
fi

[[ -n "$mountpoint" && -d "$mountpoint" ]] || fail "could not determine boot mountpoint"

echo "boot_mount=$mountpoint"

source_dir="$mountpoint/dtb/r36s/$DEVICE_NAME"
image_dir="$mountpoint/dtb/images/640"

[[ -d "$source_dir" ]] || fail "profile directory missing: $source_dir"
[[ -d "$image_dir" ]] || fail "640x480 boot-image directory missing: $image_dir"

for file in boot.ini rg351mp-uboot.dtb rk3326-r36s-linux.dtb; do
    [[ -r "$source_dir/$file" ]] || fail "missing profile file: $source_dir/$file"
done

for file in logo.bmp low_battery.bmp; do
    [[ -r "$image_dir/$file" ]] || fail "missing boot image: $image_dir/$file"
done

backup_dir="$mountpoint/select_device backup"
mkdir -p "$backup_dir"
rm -f "$backup_dir"/* 2>/dev/null || true

for file in "$mountpoint"/*.dtb "$mountpoint"/*.bmp "$mountpoint"/'DTBs installed - '*; do
    [[ -e "$file" ]] || continue
    cp -f "$file" "$backup_dir/"
done

rm -f "$mountpoint"/*.dtb
rm -f "$mountpoint"/'DTBs installed - '* 2>/dev/null || true

cp -f "$source_dir/boot.ini" "$mountpoint/boot.ini"
cp -f "$source_dir/rg351mp-uboot.dtb" "$mountpoint/rg351mp-uboot.dtb"
cp -f "$source_dir/rk3326-r36s-linux.dtb" "$mountpoint/rk3326-r36s-linux.dtb"
cp -f "$image_dir/logo.bmp" "$mountpoint/logo.bmp"
cp -f "$image_dir/low_battery.bmp" "$mountpoint/low_battery.bmp"

printf 'Selected: %s\nVariant: r36s\nConfigured manually on Linux.\n' "$DEVICE_NAME" \
    > "$mountpoint/DTBs installed - $DEVICE_NAME"

sync

for file in boot.ini rg351mp-uboot.dtb rk3326-r36s-linux.dtb; do
    cmp -s "$source_dir/$file" "$mountpoint/$file" || fail "verification mismatch: $file"
done

for file in logo.bmp low_battery.bmp; do
    cmp -s "$image_dir/$file" "$mountpoint/$file" || fail "verification mismatch: $file"
done

grep -q 'rk3326-r36s-linux.dtb' "$mountpoint/boot.ini" || fail 'boot.ini does not reference rk3326-r36s-linux.dtb'

echo "configure_complete: $DEVICE_NAME"
ls -l \
    "$mountpoint/boot.ini" \
    "$mountpoint/rg351mp-uboot.dtb" \
    "$mountpoint/rk3326-r36s-linux.dtb" \
    "$mountpoint/logo.bmp" \
    "$mountpoint/low_battery.bmp" \
    "$mountpoint/DTBs installed - $DEVICE_NAME"

sync

if [[ "$mounted_by_script" == 1 ]]; then
    udisksctl unmount -b "$boot_dev" >/dev/null 2>&1 || true
    echo "unmounted=$boot_dev"
fi
