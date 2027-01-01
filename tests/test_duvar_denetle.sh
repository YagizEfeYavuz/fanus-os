#!/usr/bin/env bash
# duvar-denetle: Fanusshell ya da duvar kâğıdı yoksa yeniden başlatmalı, ikisi de varsa hiçbir şeye dokunmamalı
set -euo pipefail
s="$(cd "$(dirname "$0")/.." && pwd)/profil/ortak/airootfs/usr/lib/fanus/duvar-denetle"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT; mkdir -p "$t/b" "$t/.local/bin"
printf '#!/bin/sh\necho qs >>%s/defter\n' "$t" >"$t/b/qs"
printf '#!/bin/sh\necho duvar >>%s/defter\n' "$t" >"$t/.local/bin/fanusshell"
printf '#!/bin/sh\n[ ! -e %s/var ] || echo "image: x"\n' "$t" >"$t/b/awww"
printf '#!/bin/sh\n[ -e %s/var ]\n' "$t" >"$t/b/pgrep"; chmod +x "$t"/b/* "$t/.local/bin/fanusshell"
calis() { : >"$t/defter"; HOME="$t" PATH="$t/b:$PATH" FANUS_ARA=0 sh "$s"; }
calis; grep -q qs "$t/defter" && grep -q duvar "$t/defter" || { echo "HATA: yeniden başlatmadı"; exit 1; }
touch "$t/var"; calis; [[ ! -s $t/defter ]] || { echo "HATA: gereksiz başlattı"; exit 1; }
echo "duvar-denetle: OK"
