#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
S="$kok/profil/ortak/airootfs/usr/share"
for d in fener mercan derin gece buzul pencere; do T="$S/plymouth/themes/fanus-$d"
    yok "$d: doldurulmamış yer yok" grep -rE '@[A-Z]+@' "$T/fanus.script" "$T/fanus-$d.plymouth"; for y in tr en; do ok "$d: parola yazısı $y" test -s "$T/baslik-$y.png"; done
    ok "$d: 52 kare" test "$(ls "$T"/kare-*.png | wc -l)" = 52; ok "$d: parola kutusu" test -s "$T/kutu.png" -a -s "$T/nokta.png"
    ok "$d: ayraçlar dengeli" bash -c 'sed "s/#.*//" "$1" | tr -cd "{}()" | awk "{a+=gsub(/{/,\"\");b+=gsub(/}/,\"\");c+=gsub(/\(/,\"\");e+=gsub(/\)/,\"\")} END{exit !(a==b&&c==e)}"' _ "$T/fanus.script"
    ok "$d: menü ve masaüstü resmi" test -s "$S/fanus/limine/$d.jpg" -a -s "$S/backgrounds/fanus/$d.jpg"; done
ok "menü kendiliğinden ilerler" grep -qx 'default_entry: 2' "$S/fanus/limine.conf"
# Arka uç, kurucu, çizimler ve duvar kâğıtları aynı manzaraları bilmeli
K="$(cd "$(dirname "$0")/.." && pwd)"; arka="$(python3 -c "import re,sys;print(*sorted(re.findall(r'\"(\w+)\"',re.search(r'^DUVAR = (.*)',open(sys.argv[1]).read(),re.M)[1])))" "$K/profil/ortak/airootfs/usr/lib/fanus/kur")"
liste() { (cd "$1" && ls ./*."$2" | sed "s#./##;s#\.$2##" | sort | tr "\n" " " | sed "s/ $//"); }
for y in "kurucu/manzara jpg" "araclar/manzara svg" "profil/ortak/airootfs/usr/share/backgrounds/fanus jpg"; do set -- $y; ok "manzaralar aynı: $1" test "$(liste "$K/$1" "$2")" = "$arka"; done
for m in $arka; do ok "kurucuda $m" grep -q "^$m:\[" "$K/kurucu/index.html"; done
exit $hata
