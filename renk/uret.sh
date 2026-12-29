#!/usr/bin/env bash
# Bir resimden bütün tema dosyalarını üretir: uret.sh <resim> <çıktı klasörü>
set -euo pipefail
burasi="$(dirname -- "$(readlink -f -- "$0")")" resim="$(readlink -f -- "$1")" cikti="$2"
mkdir -p "$cikti"; cikti="$(readlink -f -- "$cikti")"; g="$(mktemp -d)"; trap 'rm -rf -- "$g"' EXIT
printf '[config]\n' >"$g/c.toml"
for f in gtk.css cubuk.css kabuk.sh Fanus.colors kitty.conf colors.json; do
    # KDE bölümleri aynı kalıptan çoğalır: @KOPYA Ad=zemin1 zemin2@
    awk -v OFS= '
        /^\[Colors:Window\]/ {k=1; next_=1} /^@KOPYA/ {split($0,a,/[ =@]+/); ad=a[3]; z1=a[4]; z2=a[5]; print "[Colors:" ad "]"; for(i=1;i<=n;i++){s=b[i]; if(s~/^BackgroundNormal/)gsub(/surface_container\./,z1 ".",s); if(s~/^BackgroundAlternate/)gsub(/surface_container_high\./,z2 ".",s); print s}; k=0; next}
        {if(k && !/^\[/) b[++n]=$0; print}' "$burasi/$f" >"$g/$f"
    printf '[templates.%s]\ninput_path = "%s"\noutput_path = "%s"\n' "${f//./_}" "$g/$f" "$cikti/$f" >>"$g/c.toml"
done
matugen image "$resim" -c "$g/c.toml" -m dark -t scheme-tonal-spot --source-color-index 0 -q
for f in gtk.css cubuk.css kabuk.sh Fanus.colors kitty.conf colors.json; do
    [[ -s $cikti/$f ]] && ! grep -qE '\{\{|@KOPYA' "$cikti/$f" || { echo "üretilemedi: $f" >&2; exit 1; }
done
