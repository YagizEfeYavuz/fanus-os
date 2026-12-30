#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
S="$kok/profil/ortak/airootfs/usr/share"
for d in fener mercan derin gece; do T="$S/plymouth/themes/fanus-$d"
    yok "$d: doldurulmamış yer yok" grep -rE '@[A-Z]+@' "$T/fanus.script" "$T/fanus-$d.plymouth"; for y in tr en; do ok "$d: parola yazısı $y" test -s "$T/baslik-$y.png"; done
    ok "$d: 52 kare" test "$(ls "$T"/kare-*.png | wc -l)" = 52; ok "$d: parola kutusu" test -s "$T/kutu.png" -a -s "$T/nokta.png"
    ok "$d: ayraçlar dengeli" bash -c 'sed "s/#.*//" "$1" | tr -cd "{}()" | awk "{a+=gsub(/{/,\"\");b+=gsub(/}/,\"\");c+=gsub(/\(/,\"\");e+=gsub(/\)/,\"\")} END{exit !(a==b&&c==e)}"' _ "$T/fanus.script"
    ok "$d: menü ve masaüstü resmi" test -s "$S/fanus/limine/$d.jpg" -a -s "$S/backgrounds/fanus/$d.jpg"; done
ok "menü kendiliğinden ilerler" grep -qx 'default_entry: 2' "$S/fanus/limine.conf"
exit $hata
