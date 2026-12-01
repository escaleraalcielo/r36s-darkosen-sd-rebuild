# R36S dArkOSen SD-card rebuild

This repository documents how a failing stock SD card from a genuine **R36S** handheld was replaced with a new card running **dArkOSen-R36S 11112026**.

It is a rebuild record, not a firmware distribution. No firmware images, ROMs, BIOS files, save data, or copyrighted game content are stored here.

## Summary

The original card was difficult to clone directly:

- The card reported about **97.7 GB**, but its controller identified it as `SD16G`.
- Read throughput was only about **0.4–0.8 MiB/s**, making a full raw clone a roughly day-and-a-half operation.
- Its large `EASYROMS` exFAT partition would not mount: the kernel reported allocation-bitmap and superblock errors.
- The user did not need the old ROM collection preserved, so a full bit-for-bit rescue image was unnecessary.

The important irreplaceable data was therefore the small boot/configuration data, not the large ROM partition.

The replacement card was prepared with:

- **Firmware:** [dArkOSen-R36S 11112026](https://github.com/djparentx/dArkOSen-R36S/releases/tag/11112026)
- **Device profile:** `R36S-V12 2023-08-18 Panel 4`
- **Target:** a new 116.5 GB microSD card
- **Original boot evidence:** the original DTB exactly matched the community database entry `GameConsole R36s Panel 4 Type 1`

After flashing, the correct panel-specific DTB files and 640×480 boot images were copied manually on Linux, reproducing what the firmware's Windows `SELECT MODEL.bat` selector would do.

The new card booted successfully and entered the firmware's first-boot partition-expansion process.

## Original card layout

The original SD card appeared as:

| Partition | Filesystem | Label | Approximate size | Purpose |
|---|---:|---|---:|---|
| `mmcblk0p1` | FAT32 | `BOOT` | 112 MB | Kernel, initramfs, boot.ini, DTBs |
| `mmcblk0p2` | ext4 | `root` | 6.5 GB | Linux system |
| `mmcblk0p3` | exFAT | `EASYROMS` | 90.9 GB | ROMs, BIOS files, user data |

The boot partition was readable. The Linux root partition was partially readable. The large exFAT partition could not be mounted normally.

## Files saved before replacing the card

The original boot files were copied before any destructive work, including:

- `boot.ini`
- `Image`
- `uInitrd`
- `logo.bmp`
- `rg351mp-kernel.dtb`
- `rk3326-rg351mp-linux.dtb`
- `V5.txt`

These files were enough to identify the display configuration even though the ROM partition was unreliable.

## Why dArkOSen was chosen

The hardware appeared to be a genuine R36S rather than a clone. For that hardware, the maintained community recommendation is dArkOSen/dArkOSRE rather than the archived ArkOS-R3XS line or a clone-oriented ArkOS4Clone image.

dArkOSen is explicitly intended for genuine R36-family devices. The `11112026` release was the current release used for this rebuild.

## Important installation difference

The official dArkOSen instructions describe this sequence:

1. Extract the `.img` file.
2. Flash it, preferably with Rufus.
3. Run `SELECT MODEL.bat` on the boot partition.
4. Boot the console and allow the automatic expansion process to finish.

This rebuild was done from Linux. The image was written as a raw block image, then the model-selection step was performed manually by copying the files from:

```text
BOOT/dtb/r36s/R36S-V12 2023-08-18 Panel 4/
BOOT/dtb/images/640/
```

to the root of the `BOOT` partition.

No Windows machine or `.bat` execution was required.

## Update behavior

The installed `11112026` image is the final 4.4-kernel dArkOSen release. Its upstream release notes state that OTA updates are deliberately disabled because the later 5.10-kernel migration may break some devices and should be a deliberate installation decision.

Consequently, a fresh installation does not expose a normal “check for updates” action. The later `debloat` release is only a cleanup script for systems that accumulated older update files; it is not a newer firmware image and is unnecessary on this fresh installation.

For future firmware, monitor the upstream [dArkOSen-R36S releases](https://github.com/djparentx/dArkOSen-R36S/releases) rather than expecting the console's menu to update this image automatically.

## Repository contents

- [`docs/rebuild-log.md`](docs/rebuild-log.md) — chronological record of what was done and verified
- [`docs/panel-identification.md`](docs/panel-identification.md) — how the original screen-panel configuration was identified
- [`docs/first-boot.md`](docs/first-boot.md) — what happens during first boot and what not to interrupt
- [`scripts/flash-image.sh`](scripts/flash-image.sh) — example safety-checked raw-image writer
- [`scripts/configure-darkosen-panel4.sh`](scripts/configure-darkosen-panel4.sh) — Linux equivalent of the manual Panel 4 selection step

## Safety warning

The scripts are examples, not turnkey firmware-installer software.

Writing an image to the wrong block device can erase the wrong disk. Always:

1. Run `lsblk` immediately before writing.
2. Confirm the removable card's exact size and device node.
3. Prefer confirming its serial or udev properties.
4. Unmount its partitions first.
5. Never copy `/dev/sda` or any other device name blindly from this documentation.

## Firmware and game-content notice

This repository links to upstream firmware releases but does not redistribute them.

Game ROMs, BIOS files, trademarks, and copyrighted game content are not part of this repository. Users are responsible for copying only content they are legally entitled to use.
