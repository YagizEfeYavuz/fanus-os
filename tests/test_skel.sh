#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
mkdir "$tmp/r"; bash "$kok/skel.sh" "$tmp/r" >"$tmp/log" 2>&1 || tail -20 "$tmp/log"
S="$tmp/r/etc/skel"
for f in .config/hypr/hyprland.lua .config/quickshell/fanusshell/shell.qml .config/hypr/keyboard.lua Fanusshell/.git/HEAD .bashrc; do ok "$f" test -e "$S/$f"; done
ok "fanusshell bağlantısı göreli" test "$(readlink "$S/.local/bin/fanusshell")" = ../../Fanusshell/scripts/fanusshell
ok "fanusshell bağlantısı çalışır" test -x "$S/.local/bin/fanusshell"
yok "derleme yolu sızmıyor" grep -rIlE '/tmp/tmp\.|proxy-injected|127\.0\.0\.1:[0-9]{4}' "$S" --exclude-dir=tests
durum="$(git -c safe.directory='*' -C "$S/Fanusshell" status --porcelain 2>&1)"; ok "depo temiz" test -d "$S/Fanusshell" -a -z "$durum"
ok "sürüm 1.5.2" grep -x 1.5.2 "$S/Fanusshell/VERSION"
ok "bash başlangıcı korunmuş ve starship bağlı" grep -q starship "$S/.bashrc"; ok "Arch bashrc satırları" grep -q 'PS1=' "$S/.bashrc"
chmod -R a+rX "$tmp"; mkdir -m777 "$tmp/run"
hypr() { local o; o="$(setpriv --reuid=65534 --regid=65534 --clear-groups env HOME="$S" XDG_RUNTIME_DIR="$tmp/run" Hyprland --verify-config -c "$S/.config/hypr/hyprland.lua" 2>&1)"; grep -x 'config ok' <<<"$o"; }
ok "Hyprland ayarı geçerli" hypr
ok "starship fish'e bağlı" grep -q 'starship init fish' "$S/.config/fish/config.fish"
fis() { HOME="$S" XDG_CONFIG_HOME="$S/.config" LANG=tr_TR.UTF-8 TERM=xterm-256color fish -i -c "$1" 2>&1; }
o="$(fis 'set -g COLUMNS 100; fish_greeting; echo RENK=$fish_color_command[1]; yardim')"; ok "fish teması hatasız" test -z "$(grep -iE 'error|unknown|fish:|expected' <<<"$o")"
ok "fish karşılaması: çizim ve bilgi" bash -c 'grep -q "38;2;202;210;222" <<<"$1" && grep -q Çekirdek <<<"$1" && grep -q Kısayollar <<<"$1"' _ "$o"; yok "doldurulmamış renk kalmaz" grep -E '@[A-Z]+@' <<<"$o"
g="$(fis 'set -g COLUMNS 70; set -gx XDG_CURRENT_DESKTOP GNOME; fish_greeting; yardim')"; ok "GNOME'da karşılama kendi adını ve doğru ipucunu yazar" bash -c 'grep -q "GNOME" <<<"$1" && grep -q "fanus-merkez" <<<"$1" && ! grep -qE "Süper . F1|fanusshell" <<<"$1"' _ "$g"
ok "fish rengi colors.json'dan" grep -qi "RENK=$(jq -r .primary "$S/.local/state/fanusshell/colors.json" | tr -d '#')" <<<"$o"
mkdir "$tmp/c"; printf 'a\n' >"$tmp/c/x.txt"; (cd "$tmp/c" && bsdtar -cf d.tar.gz x.txt); fis "cd $tmp/c; cikar d.tar.gz; yedekle x.txt; cikar d.tar.gz" >/dev/null
ok "cikar kendi klasörüne açar" test -s "$tmp/c/d/x.txt"; ok "yedekle kopya bırakır" compgen -G "$tmp/c/x.txt.yedek-*"
rm -rf "$S/.cache"
ok "Rubik" test -s "$tmp/r/usr/share/fonts/fanus/Rubik.ttf"
ok "giriş teması" grep -q '^primary=#' "$tmp/r/usr/share/sddm/themes/fanusshell/theme.conf.user"
O="$kok/profil/ortak/airootfs/usr/share/fanus/os-release"; ok "ID=fanus" grep -x ID=fanus "$O"; ok "ID_LIKE=arch" grep -x ID_LIKE=arch "$O"
exit $hata
