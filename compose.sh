#!/usr/bin/env bash
# mkarchiso profilini üretir: compose.sh <yayin|kisisel> <hedef>
set -euo pipefail
cd "$(dirname -- "$(readlink -f -- "$0")")"
profil="${1:-}" hedef="${2:-}"
[[ $profil == yayin || $profil == kisisel ]] && [[ -n $hedef ]] || { echo "kullanım: compose.sh <yayin|kisisel> <hedef>" >&2; exit 2; }
[[ ! -e $hedef ]] || { echo "hedef zaten var: $hedef" >&2; exit 1; }
mkdir -p -- "$hedef"
cp -a profil/ortak/. "$hedef/"
rm -r "$hedef/paketler" "$hedef/kurulum-paketleri" "$hedef/skel"
listeler=(profil/ortak/paketler)
[[ -f profil/$profil/paketler ]] && listeler+=("profil/$profil/paketler")
sed -e 's/#.*//' -e '/^[[:space:]]*$/d' "${listeler[@]}" | sort -u >"$hedef/packages.x86_64"
[[ -d profil/$profil/airootfs ]] && cp -a "profil/$profil/airootfs/." "$hedef/airootfs/"
sed -i "s/@PROFIL@/$profil/" "$hedef/profiledef.sh"
cp "$hedef/pacman.conf" "$hedef/airootfs/etc/pacman.conf"
