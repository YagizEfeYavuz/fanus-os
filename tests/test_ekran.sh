#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
b="$kok/profil/ortak/airootfs/usr/lib/fanus/ekran-ayari"
dene() { rm -rf "$tmp/h"; mkdir -p "$tmp/h"; bash "$b" "$tmp/h" "00:02.0 0300: $1 (rev 02)"; }
L="$tmp/h/.config/hypr/look.lua"
for id in 8086:3ea1 1af4:1050; do dene $id; ok "$id bulanıklık kapalı" grep -x '    blur = false,' "$L"; done
for id in 8086:3ea0 10de:2484; do dene $id; yok "$id dokunulmaz" test -e "$L"; done
dene 8086:3ea0; mkdir -p "$(dirname "$L")"; echo benim >"$L"; bash "$b" "$tmp/h" "00:02.0 0300: 8086:3ea1"; ok "kullanıcının ayarı kalır" grep -x benim "$L"
rm -rf "$tmp/h"; mkdir "$tmp/h"; bash "$b" "$tmp/h" $'00:02.0 0300: 8086:3ea1\n01:00.0 0302: 10de:1c8d'; yok "ek ekran kartı varsa dokunulmaz" test -e "$L"
exit $hata
