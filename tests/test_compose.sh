#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
bash "$kok/compose.sh" yayin "$tmp/y"; bash "$kok/compose.sh" kisisel "$tmp/k"
Y="$tmp/y/packages.x86_64" K="$tmp/k/packages.x86_64"
yok "yayın listesinde Claude yok" grep -E '^claude' "$Y"
for p in claude-desktop claude-code git base-devel code; do ok "kişisel listede $p" grep -x "$p" "$K"; done
for l in "$Y" "$K"; do for p in linux-cachyos hyprland quickshell git; do ok "$(basename "$(dirname "$l")") listesinde $p" grep -x "$p" "$l"; done; done
yok "v3/v4 deposu yok" grep -E 'v3|v4' "$tmp/y/pacman.conf"
ok "imza zorunlu" grep -x 'SigLevel    = Required DatabaseOptional' "$tmp/y/pacman.conf"
bash "$kok/compose.sh" bozuk "$tmp/b" 2>/dev/null; ok "bilinmeyen profil 2 döner" test $? = 2
if command -v pacman >/dev/null; then
    mkdir -p "$tmp/db"; pacman --config "$tmp/k/pacman.conf" -b "$tmp/db" -Sy >/dev/null 2>&1
    e="$(pacman --config "$tmp/k/pacman.conf" -b "$tmp/db" -Sp $(<"$K") 2>&1 >/dev/null)"; [[ -z $e ]] || echo "$e"
    ok "bütün paketler depolarda" test -z "$e"
fi
yok "kurulan sistemde belge kısıtı yok" grep -q 'gtk-doc' "$tmp/y/airootfs/etc/pacman.conf"
ok "lisans ISO'da" cmp -s "$kok/LICENSE" "$tmp/y/airootfs/usr/share/licenses/fanus-os/LICENSE"
exit $hata
