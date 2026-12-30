#!/usr/bin/env bash
# Arka ucu gerçek bir kurulumla sınar: disk dosyasına kurar (gerçek disklere dokunmaz).
#   kur_loop.sh <airootfs.sfs> <disk.img> <uefi|bios> [disk parolası]
set -euo pipefail
sfs="$(readlink -f "$1")" img="$2" tur="$3" sifre="${4:-}"
kok="$(dirname "$(dirname "$(readlink -f "$0")")")"
[[ ! -e $img ]] || { echo "zaten var: $img" >&2; exit 1; }
truncate -s 26G "$img"
d="$(losetup -P -f --show "$img")"; trap 'losetup -d "$d"' EXIT
export FANUS_DENEME=1 FANUS_SFS="$sfs" FANUS_UEFI=$([[ $tur == uefi ]] && echo 1 || echo 0)
# Çekirdeği vfat bağlayamayan ortamlarda (konteyner) /boot geçici olarak düz klasördür;
# ayrılmadan hemen önce mtools ile gerçek FAT bölümüne kopyalanır.
if ! grep -qw vfat /proc/filesystems && ! modprobe vfat 2>/dev/null; then
    ara="$(mktemp -d)"; export PATH="$ara:$PATH" FAT_BOLUM="${d}p1"
    cat >"$ara/mount" <<'S'
#!/bin/bash
[[ "$*" == *umask=0077* ]] && exit 0
exec /usr/bin/mount "$@"
S
    cat >"$ara/umount" <<'S'
#!/bin/bash
b=/mnt/fanus/boot
if [[ "$*" == "-R /mnt/fanus" && -e $b/limine.conf ]]; then
    MTOOLS_SKIP_CHECK=1 mcopy -s -o -i "$FAT_BOLUM" "$b"/* ::/ || echo "mcopy başarısız" >&2
    rm -rf "${b:?}"/*
fi
exec /usr/bin/umount "$@"
S
    chmod +x "$ara"/*
fi
kur="$kok/profil/ortak/airootfs/usr/lib/fanus/kur"
kim="$("$kur" diskler | jq -r --arg d "$d" '.diskler[] | select(.yol == $d) | .kimlik')"
[[ -n $kim ]] || { echo "deneme diski listede yok" >&2; "$kur" diskler >&2; exit 1; }
jq -n --arg d "$d" --arg k "$kim" --arg s "$sifre" '{dil:"tr",klavye:"tr",saat:"Europe/Istanbul",disk:$d,kimlik:$k,sifre:$s,ad:"Deneme",kullanici:"deneme",parola:"fanus123",bilgisayar:"fanus",masaustu:"hypr",duvar:"mercan"}' | "$kur" basla
