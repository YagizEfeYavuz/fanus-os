# Fanus OS

**English** · [Türkçe](README.tr.md)

An Arch-based Linux distribution whose desktop is [Fanusshell](https://github.com/YagizEfeYavuz/Fanusshell) (Hyprland). The kernel and a few tools come from CachyOS's generic `x86_64` repository.

**Status: first test build.** Do not install it on a computer that holds important data.

## Try it

1. Write the ISO to a USB stick of at least 4 GB (Ventoy, balenaEtcher or `dd`). Everything on the stick is erased.
2. Boot from the stick. Secure Boot must be off.
3. The desktop opens by itself. Close the installer to look around first: check Wi-Fi, sound, brightness and sleep.

If the screen stays blank, choose the "güvenli grafik" (safe graphics) line in the boot menu.

## Install

**Back up first.** Choosing the whole disk erases everything on it for good. Installing needs no internet.

## Build the ISO

On an Arch-based system with the `[cachyos]` repository enabled:

```bash
sudo pacman -S --needed archiso hyprland starship rsync jq git
sudo ./derle.sh yayin
```

The ISO lands in `out/`. The `kisisel` profile adds Claude and development tools.

## Test

```bash
for t in compose ekran skel kurulum; do sudo bash tests/test_$t.sh; done
sudo bash tests/test_iso.sh out/<iso> yayin
```

`tests/vm.py` boots the ISO in QEMU.

## Not there yet

Desktops other than Hyprland, the animated installer, boot themes and Plymouth, the Fanus apps, NVIDIA's own driver, Secure Boot.
