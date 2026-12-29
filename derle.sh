#!/usr/bin/env bash
# ISO derler. Arch tabanlı bir sistemde root olarak: ./derle.sh <yayin|kisisel>
# Gerekenler: archiso hyprland starship rsync jq git, cachyos-keyring; pacman'de [cachyos] deposu.
set -euo pipefail
cd "$(dirname -- "$(readlink -f -- "$0")")"
profil="${1:-}" is="${FANUS_WORK:-$PWD/work}/$1" cikti="${FANUS_OUT:-$PWD/out}"
((EUID == 0)) || { echo "root gerekli: sudo ./derle.sh $profil" >&2; exit 1; }
[[ ! -e $is ]] || { echo "önceki derleme duruyor, önce sil: $is" >&2; exit 1; }
mkdir -p "$is" "$cikti"
./compose.sh "$profil" "$is/profil"
./skel.sh "$is/profil/airootfs"
[[ ! -f profil/$profil/ek.sh ]] || bash "profil/$profil/ek.sh" "$is/profil/airootfs"
mkdir -p "$is/profil/airootfs/usr/share/fanus/kurucu"
python3 kurucu/derle.py gercek "$is/profil/airootfs/usr/share/fanus/kurucu/index.html"
# Kurulumda internetsiz kurulacak paketler (imzaları burada doğrulanır)
p="$is/profil/airootfs/usr/share/fanus/paketler"; mkdir -p "$p" "$is/db" "$is/indir"
mapfile -t liste < <(sed -e 's/#.*//' -e '/^\s*$/d' profil/ortak/kurulum-paketleri)
pacman --config "$is/profil/pacman.conf" -b "$is/db" --cachedir "$is/indir" -Syddw --noconfirm "${liste[@]}"
cp "$is"/indir/*.pkg.tar.zst "$p/"
# Deneme derlemesi: sıkıştırma çok daha hızlı, ISO daha büyük.
[[ -z ${FANUS_HIZLI:-} ]] || sed -i "s/^airootfs_image_tool_options=.*/airootfs_image_tool_options=('-comp' 'lz4' '-b' '256K')/" "$is/profil/profiledef.sh"
mkarchiso -v -w "$is/iso" -o "$cikti" "$is/profil"
iso="$(ls -t "$cikti"/fanus-os-"$profil"-*.iso | head -n1)"
(cd "$cikti" && sha256sum "$(basename "$iso")" >"$(basename "$iso").sha256")
echo "hazır: $iso ($(du -h --apparent-size "$iso" | cut -f1))"
