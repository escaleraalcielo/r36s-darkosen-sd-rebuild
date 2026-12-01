# R36S panel identification

R36S units are not all identical. Motherboard revisions and display panels vary, and installing an image configured for the wrong hardware can produce a black screen or broken hardware functions.

The most reliable evidence is the original card's boot partition. If the original system booted, its DTB files encode the display-panel initialization sequence known to work with that console.

## Files to preserve first

Before flashing or modifying anything, copy at least these files from the original `BOOT` partition:

```text
boot.ini
*.dtb
logo.bmp
Image
uInitrd
```

Do not overwrite the originals. Store them in a separate backup directory.

## Evidence found on this console

The original boot partition contained a small empty file named:

```text
V5.txt
```

In the archived ArkOS-R3XS naming convention, the Panel 4 download was also referred to as `V5`. That was a useful clue, but it was not treated as sufficient proof by itself.

The stronger evidence was the original DTB:

```text
rk3326-rg351mp-linux.dtb
MD5: 4863e7544738df62eaae4a1bec031fd9
```

That MD5 exactly matched a community DTB database entry named:

```text
GameConsole -> GameConsole R36s Panel 4 Type 1
```

## Checking the replacement DTB

The selected dArkOSen profile was:

```text
R36S-V12 2023-08-18 Panel 4
```

Both the original and replacement DTBs were decompiled with the Device Tree Compiler:

```sh
dtc -I dtb -O dts -o original.dts rk3326-rg351mp-linux.dtb
dtc -I dtb -O dts -o replacement.dts rk3326-r36s-linux.dtb
```

The `panel-init-sequence` lines were extracted and compared. They matched exactly.

That matters because the sequence is the low-level display initialization data sent to the panel. An exact match is strong evidence that the replacement configuration targets the same panel family.

## Panel number versus motherboard revision

A panel number is not always a complete hardware profile.

The exact DTB database match identified the panel configuration, while dArkOSen's selector profiles are named after motherboard/model strings. In this rebuild the available explicit Panel 4 genuine-R36S profile was:

```text
R36S-V12 2023-08-18 Panel 4
```

That was the best evidence-based match for the original boot files.

If a device boots with a black screen, distorted display, missing audio, non-functional controls, missing Wi-Fi, or incorrect LEDs, stop and re-check the motherboard/profile instead of repeatedly flashing the same configuration.

## Practical rule

Do not choose a DTB only because the console looks identical externally. Genuine and clone devices can share shells while using different panels, power circuits, controls, or wireless hardware.

Preserve the original boot files before experimenting. They are the easiest way to recover the correct display configuration.
