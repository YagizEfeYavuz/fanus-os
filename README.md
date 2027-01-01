# Fanus OS

**English** · [Türkçe](README.tr.md)

![The Fanus OS desktop with Fanus Center open](docs/resimler/masaustu.jpg)

An Arch-based Linux distribution whose desktop is [Fanusshell](https://github.com/YagizEfeYavuz/Fanusshell) (Hyprland). The kernel and a few tools come from CachyOS's generic `x86_64` repository.

**Status: testing before 1.0.** There is no ready-made ISO yet; it will appear on the [Releases](https://github.com/YagizEfeYavuz/fanus-os/releases) page. So far it has only been tried in virtual machines, not on a real computer. Do not install it on a computer that holds important data.

## What it looks like

Pick one of six views; the boot menu, login screen, desktop and terminal take their colours from it. The installer and Fanus Center speak Turkish and English.

![The six views](docs/resimler/manzaralar.jpg)

| Installer | Terminal |
|---|---|
| ![The installer's desktop page](docs/resimler/kurucu.jpg) | ![The fish greeting in a see-through kitty](docs/resimler/terminal.jpg) |

Sixteen other desktops can be chosen besides Hyprland:

![Nine of the desktops](docs/resimler/masaustleri.jpg)

## Try it

1. Write the ISO (until it is released you have to [build it yourself](#build-the-iso)) to a USB stick of at least 4 GB (Ventoy, balenaEtcher or `dd`). Everything on the stick is erased.
2. Boot from the stick. Secure Boot must be off.
3. The desktop opens by itself. Choose "Try without installing" to look around first: check Wi-Fi, sound, brightness and sleep.

If the screen stays blank, choose the "güvenli grafik" (safe graphics) line in the boot menu.

## Install

**Back up first.** The disk you choose is erased completely; installing beside Windows is not possible yet.

The installer is our own: language, keyboard, disk, account, desktop, view, summary. Hyprland installs offline; GNOME, KDE Plasma, COSMIC, Cinnamon, Budgie, Xfce, MATE, LXQt, LXDE, Niri, Umbriel, MangoWM, Sway, Wayfire, i3 and Qtile are downloaded during installation. Disk encryption is optional. The log is in `/var/log/fanus-kur.log`.

## What is inside

- The **Fanusshell** desktop in the colours of the view you pick; the boot menu, boot animation and login screen use the same view.
- **Six original views:** Lighthouse, Coral, Deep sea, Harbour at night, Iceberg, Windowsill. A small orange fish hides in each.
- **Fanus Center:** updates, restore points, more desktops, changing the view.
- **Everyday programs:** images, PDF, video, text, archives, calculator, disks and system monitor.
- **Names:** the kernel appears as `Fanus OS <version>` in the boot menu and the repository as `fanus` during updates. The kernel and the packages in it are CachyOS's; they come unmodified from its mirror and are checked with its key.
- The **fish** shell with colours from the wallpaper and icons drawn for this project. The kitty terminal uses the same colours and is slightly transparent. Type `fanus` for help.
- Country and time zone in the installer, and 600 keyboard layouts. Layouts without Latin letters get a US layout beside them (Alt + Shift).
- The clock and the package keys are repaired when the USB starts, when a desktop is installed and when Fanus Center updates.
- Btrfs and Snapper: a restore point before every update. If the system will not start, choose an earlier day in the boot menu (Snapshots in Limine, "Go back in time" in GRUB), then make it permanent from Fanus Center.
- Boot manager: Limine (recommended), GRUB or systemd-boot, chosen under the disk step of the installer. systemd-boot has no themes and needs UEFI.

## Build the ISO

On an Arch-based system with the `[cachyos]` repository enabled:

```bash
sudo pacman -S --needed archiso hyprland starship rsync jq git fish matugen
sudo ./derle.sh yayin
```

The ISO lands in `out/`. The `kisisel` profile adds Claude and development tools.

## Test

```bash
for t in compose ekran skel kurulum temalar; do sudo bash tests/test_$t.sh; done
python3 tests/test_kur.py                 # the installer's disk safety
node tests/test_kurucu_ekrani.js          # the installer's screen (playwright)
sudo bash tests/test_iso.sh out/<iso> yayin
```

`tests/vm.py` boots the ISO in QEMU.

## Not there yet

Installing beside Windows; NVIDIA's own driver; Secure Boot.

## License

The code, artwork and themes in this repository are under the [MIT](LICENSE) license. The GRUB menu font is built from Rubik, which is under the [SIL Open Font License](profil/ortak/airootfs/usr/share/fanus/grub/OFL.txt). Packages inside the ISO (the kernel, Hyprland, Firefox and the rest) keep their own licenses; the texts are in `/usr/share/licenses` on the installed system.
