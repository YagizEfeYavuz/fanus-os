#!/usr/bin/env bash
# Fanus Merkez'in masaüstü verisi ve manzara değiştirme betiği
. "$(dirname "$0")/lib.sh"
P="$kok/profil/ortak/airootfs"; J="$P/usr/share/fanus/merkez/masaustleri.json"
ok "kurulabilen her masaüstünün kaydı var" python3 - "$J" "$P/usr/lib/fanus/kur" "$P/usr/share/fanus/masaustu/liste.sh" <<'PY'
import json,re,sys
m=json.load(open(sys.argv[1])); kur=re.findall(r'"(\w+)"',re.search(r"^MASAUSTU = \((.*?)\)",open(sys.argv[2]).read(),re.M)[1]); liste=re.findall(r"PAKET\[(\w+)\]=",open(sys.argv[3]).read())
assert not (set(kur)|set(liste))-set(m), (set(kur)|set(liste))-set(m)
for k,v in m.items():
    assert len(v["kisayol"])==6 and v["dugme"], k
    for s in v["kisayol"]+v["dugme"]: assert s["tr"] and s["en"], k
PY
kim() { XDG_CURRENT_DESKTOP="$1" XDG_SESSION_DESKTOP= DESKTOP_SESSION="${2:-}" FANUS_MASALAR="$J" python3 "$P/usr/lib/fanus/merkez-is" genel | python3 -c 'import json,sys; m=json.load(sys.stdin)["masaustu"]; print(m["ad"] if m else "-")'; }
for x in "GNOME|GNOME" "KDE|KDE Plasma" "Budgie:GNOME|Budgie" "XFCE|Xfce" "X-Cinnamon|Cinnamon" "sway:wlroots|Sway" "Hyprland|Hyprland" "LXQt:labwc:wlroots|LXQt" "Wayfire:wlroots|Wayfire" "bilinmeyen|-"; do ok "oturum: $x" test "$(kim "${x%|*}")" = "${x#*|}"; done
ok "adı olmayan oturum (LXDE)" test "$(kim "" /usr/share/xsessions/LXDE)" = LXDE
# Manzara: yalnızca Fanus resimleri değişir, kullanıcının kendi resmine dokunulmaz
H="$tmp/ev"; mkdir -p "$H/.config/fanus" "$H/.config/sway" "$tmp/bin" "$tmp/bg"; for k in pkill setsid; do printf '#!/bin/sh\nexit 0\n' >"$tmp/bin/$k"; chmod +x "$tmp/bin/$k"; done
for m in fener gece; do : >"$tmp/bg/$m.jpg"; done; sed "s#/usr/share/backgrounds/fanus#$tmp/bg#g" "$P/usr/lib/fanus/manzara" >"$tmp/manzara"
printf 'swaybg -m fill -i %s/fener.jpg &\n' "$tmp/bg" >"$H/.config/fanus/baslat.sh"; echo 'output * bg /home/x/benim.jpg fill' >"$H/.config/sway/config"
HOME="$H" XDG_CONFIG_HOME= XDG_CURRENT_DESKTOP=sway:wlroots PATH="$tmp/bin:$PATH" sh "$tmp/manzara" gece
ok "Sway'de manzara değişir ve kalıcıdır" grep -q "$tmp/bg/gece.jpg" "$H/.config/fanus/baslat.sh"; ok "kullanıcının kendi resmi kalır" grep -q /home/x/benim.jpg "$H/.config/sway/config"
ok "seçili manzara kaydedilir" test "$(readlink "$H/.local/state/fanusshell/current-wallpaper")" = "$tmp/bg/gece.jpg"
yok "olmayan manzara reddedilir" env HOME="$H" sh "$tmp/manzara" yok
yok "başka masaüstü eklenince kitty ayarı ezilmez" grep -q 'yaz(".config/kitty/kitty.conf"' "$P/usr/lib/fanus/masaustu-gorunum"
ok "kurucunun penceresi ile uygulama kaydı aynı adda" bash -c "[ -f '$P/usr/share/applications/'\$(sed -nE 's/.*application_id=\"([^\"]+)\".*/\1/p' '$P/usr/lib/fanus/kurucu').desktop ]"
ok "fanus simgesi yerinde" test -s "$P/usr/share/icons/hicolor/scalable/apps/fanus.svg"
ok "fanus-merkez komutu var" test "$(readlink "$P/usr/local/bin/fanus-merkez")" = /usr/lib/fanus/merkez
exit $hata
