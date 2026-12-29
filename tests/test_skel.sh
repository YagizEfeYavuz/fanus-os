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
ok "Rubik" test -s "$tmp/r/usr/share/fonts/fanus/Rubik.ttf"
ok "giriş teması" grep -q '^primary=#' "$tmp/r/usr/share/sddm/themes/fanusshell/theme.conf.user"
O="$kok/profil/ortak/airootfs/usr/share/fanus/os-release"; ok "ID=fanus" grep -x ID=fanus "$O"; ok "ID_LIKE=arch" grep -x ID_LIKE=arch "$O"
exit $hata
