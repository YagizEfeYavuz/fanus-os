#!/usr/bin/env bash
# Üretilen ayarları her programın kendi denetleyicisiyle sınar (sway, niri, i3, qtile, mango, umbriel, waybar kurulu olmalı).
. "$(dirname "$0")/lib.sh"
P="$kok/profil/ortak/airootfs"; mkdir -p "$tmp/r/usr/share/fanus/renk"
for d in fener gece; do bash "$kok/renk/uret.sh" "$P/usr/share/backgrounds/fanus/$d.jpg" "$tmp/r/usr/share/fanus/renk/$d" >/dev/null 2>&1; done
g() { mkdir -p "$tmp/$1"; python3 "$P/usr/lib/fanus/masaustu-gorunum" "$1" "$2" "$tmp/$1" "$3" "$4" "$tmp/r" >"$tmp/$1.log" 2>&1 || { cat "$tmp/$1.log"; return 1; }; }
for m in gnome kde cosmic cinnamon budgie xfce mate lxqt lxde niri umbriel mango sway wayfire i3 qtile; do ok "$m üretildi" g $m gece tr f; done
renk="$(jq -r .primary "$tmp/r/usr/share/fanus/renk/gece/colors.json")"
command -v cosmic-settings >/dev/null && ok "COSMIC bütün temayı manzaranın renginden hesapladı" grep -riq "base: \"$renk" "$tmp/cosmic/.config/cosmic"
yok "COSMIC dosyalarının hepsi sahibine geçecek" bash -c 'comm -13 <(sort "$1.log") <(find "$1/.config/cosmic" -type f | sort) | grep .' _ "$tmp/cosmic"
ok "GNOME'da Süper+Q pencereyi kapatır, dock almaz" bash -c "grep -rhq \"^shortcut=@as \[\]\" '$tmp' && grep -rhq \"^close=.*<Super>q\" '$tmp'"
mkdir -p "$tmp/r/usr/share/lxqt"; printf '[X.1]\nEnabled=true\nExec=xdg-screensaver, lock\n' >"$tmp/r/usr/share/lxqt/globalkeyshortcuts.conf"; g lxqt gece tr f >/dev/null; g lxde gece tr f >/dev/null
ok "LXQt ve LXDE ekranı kilitleyebilir" bash -c 'grep -q "Exec=.*xss-lock -- /usr/lib/fanus/kilit" "$1/etc/xdg/autostart/fanus-kilit.desktop" && grep -q "Exec=loginctl, lock-session" "$2/.config/lxqt/globalkeyshortcuts.conf" && grep -q "Enabled=false" "$2/.config/lxqt/globalkeyshortcuts.conf" && grep -q "^lock_command=loginctl" "$1/etc/xdg/lxqt/session.conf"' _ "$tmp/r" "$tmp/lxqt"
ok "seçili manzara kaydedilir" test "$(readlink "$tmp/lxqt/.local/state/fanusshell/current-wallpaper")" = /usr/share/backgrounds/fanus/gece.jpg
. "$P/usr/share/fanus/masaustu/liste.sh"
kilit_var() { for m in "${!PAKET[@]}"; do case $m in gnome|kde|cosmic|cinnamon|budgie) continue;; esac; grep -qE 'screensaver|swaylock|i3lock' <<<"${PAKET[$m]}" || { echo "$m"; return 1; }; done; }
ok "her masaüstünün bir ekran kilidi var" kilit_var
ok "MATE ekran görüntüsü alabilir" grep -q mate-utils <<<"${PAKET[mate]}"
ok "KDE açılış ekranı üretildi ve seçili" bash -c "f=\$(find '$tmp' -name Splash.qml | head -1); [ -n \"\$f\" ] && grep -q 'backgrounds/fanus/gece.jpg' \"\$f\" && ! grep -q '##\|{Z}\|{{' \"\$f\" && grep -rq 'Theme=org.fanus.desktop' '$tmp' --include=ksplashrc"
yok "Qt 6 yazı tipi satırları eski biçimde değil" grep -rE 'Rubik,[0-9]+,-1,5,[0-9]+,0,0,0,0,0("|$)' "$tmp" --include=kdeglobals --include='*.conf'
chmod -R a+rX "$tmp"; chmod 755 "$tmp"; mkdir -m777 "$tmp/run"
u() { setpriv --reuid=65534 --regid=65534 --clear-groups env HOME="$tmp/$1" XDG_RUNTIME_DIR="$tmp/run" "${@:2}" >"$tmp/cikti" 2>&1; local s=$?; ((s)) && head -12 "$tmp/cikti" | cut -c1-200 >&2; return $s; }
chown -R 65534 "$tmp"/{sway,niri,i3,qtile,mango,umbriel}
d() { echo "-- $1"; if u "${@:1}"; then echo "  tamam  $1 ayarı geçerli"; else echo "  HATA   $1 ayarı"; hata=1; fi; }
d sway env WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 sway -C -c "$tmp/sway/.config/sway/config"
d niri niri validate -c "$tmp/niri/.config/niri/config.kdl"
d i3 i3 -C -c "$tmp/i3/.config/i3/config"
d qtile python3 -c "import runpy,sys; runpy.run_path('$tmp/qtile/.config/qtile/config.py')"
d mango mango -p -c "$tmp/mango/.config/mango/config.conf"
d umbriel umbriel config validate -c "$tmp/umbriel/.config/umbriel/config.toml"
for f in "$tmp"/{sway,niri,mango,wayfire,umbriel}/.config/waybar/config.jsonc; do ok "waybar $(basename "$(dirname "$(dirname "$(dirname "$f")")")")" jq -e . "$f"; done
yok "None sızmamış" grep -rnE 'None[^,;)]|\{\{' "$tmp"/{niri,mango,wayfire,umbriel,sway,i3}/.config
# Terminal renkleri: palet varsa ondan, bozuksa ya da yoksa Fener
kr() { XDG_STATE_HOME="$tmp/kr" python3 "$P/usr/lib/fanus/kitty-renk.py"; }; mkdir -p "$tmp/kr/fanusshell"; ok "kitty: palet yokken" bash -c "grep -qx 'background #19120e' <<<\"$(kr)\""
echo '{"surface":"#fdf8ff","on_surface":"#1c1b20","primary":"#65558f","on_primary":"#ffffff"}' >"$tmp/kr/fanusshell/colors.json"; ok "kitty: açık renk paleti" bash -c "grep -qx 'background #fdf8ff' <<<\"$(kr)\" && grep -qx 'color1 #a8322b' <<<\"$(kr)\""
echo '{"surface":"#fff\nshell sh","on_surface":3' >"$tmp/kr/fanusshell/colors.json"; ok "kitty: bozuk dosya" bash -c "grep -qx 'background #19120e' <<<\"$(kr)\""
# İki düzenli klavye (Latin olmayan)
for m in gnome kde cosmic sway niri wayfire i3 mango; do python3 "$P/usr/lib/fanus/masaustu-gorunum" $m gece "$tmp/iki-$m" us,ru ,phonetic "$tmp/iki-kok-$m" >/dev/null 2>&1 || python3 "$P/usr/lib/fanus/masaustu-gorunum" $m gece "$tmp/iki-$m" us,ru ,phonetic "$tmp/r" >/dev/null 2>&1; done; ok "iki klavye düzeni ve geçiş tuşu" bash -c "grep -rhq alt_shift_toggle '$tmp'/iki-sway && grep -rhq alt_shift_toggle '$tmp'/iki-niri && grep -rhq alt_shift_toggle '$tmp'/iki-i3 && grep -rhq alt_shift_toggle '$tmp'/iki-cosmic"
ok "sway iki düzeni kabul eder" bash -c "sway -C -c '$tmp/iki-sway/.config/sway/config' 2>&1 | grep -viE 'error' >/dev/null; ! sway -C -c '$tmp/iki-sway/.config/sway/config' 2>&1 | grep -qi 'error on line'"
exit $hata
