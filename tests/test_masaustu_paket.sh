#!/usr/bin/env bash
# Her masaüstünün paketleri depolarda var mı, oturum dosyası gerçekten o paketlerden mi geliyor?
. "$(dirname "$0")/lib.sh"
. "$kok/profil/ortak/airootfs/usr/share/fanus/masaustu/liste.sh"
cp "$kok/profil/ortak/pacman.conf" "$tmp/p.conf"; mkdir "$tmp/db"
pacman --config "$tmp/p.conf" -b "$tmp/db" -Sy >/dev/null 2>&1; pacman --config "$tmp/p.conf" -b "$tmp/db" -Fy >/dev/null 2>&1
for m in "${!PAKET[@]}"; do
    e="$(pacman --config "$tmp/p.conf" -b "$tmp/db" -Sp ${PAKET[$m]} 2>&1 >/dev/null | grep -v warning)"; ok "$m paketleri" test -z "$e"; [[ -z $e ]] || echo "$e" | head -5
    f="$(pacman --config "$tmp/p.conf" -b "$tmp/db" -Fq "/usr/share/wayland-sessions/${OTURUM[$m]}.desktop" "/usr/share/xsessions/${OTURUM[$m]}.desktop" 2>/dev/null)"; ok "$m oturumu (${OTURUM[$m]}): $(echo $f)" test -n "$f"
    [[ -n $f ]] || pacman --config "$tmp/p.conf" -b "$tmp/db" -Fq -x "usr/share/(wayland-|x)sessions/.*${m}.*" | head
done
exit $hata
