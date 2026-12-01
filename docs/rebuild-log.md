# Rebuild log

This is the concise chronological record of the SD-card rebuild.

## 1. Original card inspection

The original card appeared as a multi-partition boot card rather than as a simple removable drive:

```text
mmcblk0       97.7G disk
├─mmcblk0p1   112M  vfat  BOOT
├─mmcblk0p2   6.5G  ext4  root
└─mmcblk0p3   90.9G exfat EASYROMS
```

Kernel messages showed that the `EASYROMS` exFAT volume was not cleanly unmounted and then failed mount verification:

```text
Volume was not properly unmounted
failed to load alloc-bitmap
failed to recognize exfat type
can't read superblock
```

A raw whole-card clone was started but measured only about 0.4–0.8 MiB/s. For a 97.7 GB card that implied an impractical copy time of well over 30 hours, without any guarantee that the failing flash media would complete it.

The raw clone was therefore abandoned. The partial image file was deleted.

## 2. Evidence preserved from the original card

The small boot partition was copied successfully. The important files included:

```text
boot.ini
Image
uInitrd
logo.bmp
rg351mp-kernel.dtb
rk3326-rg351mp-linux.dtb
V5.txt
```

Some user-configuration files were also copied from the readable ext4 root filesystem. The ROMs themselves were intentionally not recovered because the user said they were not important and could be obtained again.

The original SD card was not written to or modified.

## 3. Panel identification

The original main DTB checksum was:

```text
4863e7544738df62eaae4a1bec031fd9  rk3326-rg351mp-linux.dtb
```

That checksum exactly matched the community DTB identification database entry:

```text
GameConsole -> GameConsole R36s Panel 4 Type 1
```

The old `V5.txt` marker was consistent with the ArkOS community naming convention in which the `V5` download corresponds to Panel 4.

The replacement dArkOSen profile selected from the firmware image was:

```text
R36S-V12 2023-08-18 Panel 4
```

The original and replacement DTBs were decompiled with `dtc`. Their `panel-init-sequence` lines matched exactly. This verified that the selected replacement DTB drives the same display-panel initialization sequence as the original card.

## 4. Firmware acquisition

The release used was:

```text
djparentx/dArkOSen-R36S
tag: 11112026
```

Downloaded assets:

```text
dArkOSen_R36_11112026.7z.001  1,415,577,600 bytes
dArkOSen_R36_11112026.7z.002  1,351,625,024 bytes
```

Both downloaded file sizes exactly matched the sizes reported by the GitHub release API.

The release did not provide a SHA checksum in its release notes, so byte counts were used only as a download sanity check.

## 5. Extraction

The split archive was extracted using a standalone 7-Zip binary. 7-Zip reported:

```text
Everything is Ok
Size:       7930380288
Compressed: 2767202624
```

The resulting image was:

```text
dArkOSen_R36_11112026.img  7,930,380,288 bytes
```

Its partition table was inspected before writing:

```text
partition 1: 100 MiB FAT32  boot
partition 2: 7.2 GiB Linux  root filesystem
partition 3: 100 MiB exFAT  EASYROMS placeholder
```

## 6. Target-card verification

Before writing, the target removable card was checked by:

- exact byte size,
- removable USB card-reader identity,
- udev serial,
- absence of mounted partitions.

A first write attempt intentionally stopped before writing because the scripted expected byte size did not match the card's measured byte size. That was the safety check working as designed. After correcting the expected value to the measured card size and rechecking the device identity, the write proceeded.

The target byte size was:

```text
125069950976 bytes
```

The serial check was also verified locally, but the serial is omitted from this public documentation.

## 7. Flashing

The image was written directly to the target card with `dd` using:

- 4 MiB blocks,
- progress output,
- `conv=fsync`,
- a final `sync`.

`dd` completed with matching input/output record counts and copied:

```text
7930380288 bytes
```

The card was not removed until synchronization completed.

After kernel partition-table refresh, the new card showed:

```text
sda   116.5G
├─sda1  100M  vfat  BOOT
├─sda2  7.2G  btrfs ROOTFS
└─sda3  100M  exfat EASYROMS
```

## 8. Manual model selection on Linux

The unmodified image's boot configuration defaulted to a different R36-family model. The boot files were therefore replaced with the correct Panel 4 profile.

The following files were copied from the firmware's own selection directory to the root of `BOOT`:

```text
boot.ini
rg351mp-uboot.dtb
rk3326-r36s-linux.dtb
```

The standard 640×480 R36S boot images were also copied:

```text
logo.bmp
low_battery.bmp
```

The previous default DTB and bitmap files were first backed up into:

```text
BOOT/select_device backup/
```

A marker file was created:

```text
DTBs installed - R36S-V12 2023-08-18 Panel 4
```

The copied files were verified with `cmp`, and `boot.ini` was checked to ensure it loaded:

```text
rk3326-r36s-linux.dtb
```

The boot partition was then synced and cleanly unmounted.

## 9. First boot result

The card was inserted into the R36S and powered on.

The console successfully booted and began the firmware's first-boot expansion process. That process expands the root filesystem and recreates/expands `EASYROMS` across the remaining space on the card, with reboots as part of installation.

See [first-boot.md](first-boot.md) for the operational details.

## 10. ROM restoration

After the new installation had booted, a separate already-populated SD card was connected through a USB adapter. This was not the failing original card.

The copy direction was verified before transferring:

```text
source:       USB card EASYROMS partition
destination:  new dArkOS card EASYROMS partition
```

A stale read-only FUSE mount left over from the earlier recovery attempt was removed before mounting the real destination partition. This mattered because the stale mount could otherwise have shown misleading contents and was not writable.

The transfer used `rsync` in merge mode, without deleting destination-side template files:

```text
files transferred: 8,425 regular files
transferred data:  35.48 GB
deleted files:     0
```

After completion, the same `rsync` comparison was run again in dry-run mode and reported zero differences. Both cards also reported the same approximate usage: 34 GB used on each `EASYROMS` filesystem.

All partitions on both cards were then synced and cleanly unmounted.
