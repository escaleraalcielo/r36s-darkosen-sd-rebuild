# First boot and automatic expansion

A freshly flashed dArkOSen card is not yet using the full capacity of a large microSD card.

The image written to the card starts with small partitions similar to:

```text
BOOT      100 MB FAT32
ROOTFS    7.2 GB btrfs
EASYROMS  100 MB exFAT placeholder
```

The small `EASYROMS` partition is intentional. It is expanded during first boot.

## What happens

The boot partition contains:

```text
firstboot.sh
expandtoexfat.sh
```

During first boot, `firstboot.sh` invokes `expandtoexfat.sh`.

The expansion script:

1. Expands the root filesystem.
2. Recreates or expands the third partition.
3. Formats it as exFAT with the label `EASYROMS`.
4. Uses the remaining free space on the SD card.
5. Reboots the console as part of the process.

The console may reboot more than once. This is normal.

## Recommended first-boot procedure

1. Insert the newly prepared card into the console's main OS card slot.
2. Remove the second SD card if one is installed.
3. Do not have the charger connected during the installation process.
4. Power on the console.
5. Wait for the expansion and reboot process to finish.
6. Do not power off the console because the screen appears idle or the device reboots.

Only after the system reaches the normal EmulationStation interface should ROMs, BIOS files, or a second card be added.

## If expansion fails

The firmware's own script reports failure and reboots into the system when it cannot complete the expansion. In that case, do not keep power cycling repeatedly. Re-check:

- SD-card quality,
- image extraction integrity,
- whether the write completed and synced,
- selected DTB/profile,
- power source and battery state.

A very cheap or failing microSD card can produce exactly the same kind of corruption that made the original card unreliable.
