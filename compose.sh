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
install -Dm644 LICENSE "$hedef/airootfs/usr/share/licenses/fanus-os/LICENSE"
sed -i "s/@PROFIL@/$profil/" "$hedef/profiledef.sh"
# ISO'daki ve kurulan sistemdeki depo adı "fanus"tur; istekler /usr/lib/fanus/depo üzerinden CachyOS aynasına gider.
# Derleme bu servise bağlı olmasın diye dıştaki dosya asıl adıyla kalır.
awk '/^\[cachyos\]/ {print "# Paketler CachyOS deposundan gelir (bkz. /usr/lib/fanus/depo) ve onun anahtarıyla imzalıdır."; print "[fanus]"; b=1; next}
     b && /^Server/ {print "Server = http://127.0.0.1:8733"; print "Server = https://mirror.cachyos.org/repo/$arch/cachyos"; b=0; next} {print}' "$hedef/pacman.conf" >"$hedef/airootfs/etc/pacman.conf"
grep -q '^\[fanus\]' "$hedef/airootfs/etc/pacman.conf"
# ISO 2 GiB'ın altında kalsın diye geliştirici belgeleri yazılmaz (lisanslar kalır). Kurulan sistemin pacman.conf'unda bu yoktur.
sed -i 's#^NoExtract .*#&\nNoExtract   = usr/share/doc/* usr/share/gtk-doc/* !usr/share/doc/*/LICENSE* !usr/share/doc/*/COPYING* !usr/share/doc/*/copyright*#' "$hedef/pacman.conf"
grep -q '^NoExtract .*gtk-doc' "$hedef/pacman.conf"
