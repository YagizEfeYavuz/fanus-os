#!/usr/bin/env bash
# shellcheck disable=SC2034
iso_name="fanus-os-@PROFIL@"
iso_label="FANUS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Fanus OS"
iso_application="Fanus OS canlı ortam ve kurulum"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="fanus"
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '19' '-b' '1M')
file_permissions=(
  ["/usr/lib/fanus/ekran-ayari"]="0:0:755"
  ["/usr/lib/fanus/kurulum-sonu"]="0:0:755"
  ["/usr/lib/fanus/kurulum-basi"]="0:0:755"
  ["/usr/lib/fanus/masaustu-kur"]="0:0:755"
  ["/usr/lib/fanus/masaustu-gorunum"]="0:0:755"
  ["/usr/lib/fanus/duvar-denetle"]="0:0:755"
  ["/usr/lib/fanus/manzara"]="0:0:755"
  ["/usr/lib/fanus/manzara-yaz"]="0:0:755"
  ["/usr/lib/fanus/manzara-sistem"]="0:0:755"
  ["/usr/lib/fanus/depo"]="0:0:755"
  ["/usr/lib/fanus/acilis"]="0:0:755"
  ["/usr/lib/fanus/geri-don"]="0:0:755"
  ["/usr/lib/fanus/anahtar-onar"]="0:0:755"
  ["/usr/lib/fanus/kitty-renk.py"]="0:0:755"
  ["/usr/lib/fanus/gecmis-ac"]="0:0:755"
  ["/etc/boot/hooks/post.d/50-fanus-ad"]="0:0:755"
  ["/usr/lib/fanus/merkez"]="0:0:755"
  ["/usr/lib/fanus/merkez-is"]="0:0:755"
  ["/usr/lib/fanus/kur"]="0:0:755"
  ["/usr/lib/fanus/kurucu"]="0:0:755"
)
