#!/usr/bin/env bash
# test_iso.sh <iso> <yayin|kisisel>
. "$(dirname "$0")/lib.sh"
iso="$1" profil="$2"
osirrox -indev "$iso" -extract /fanus/x86_64/airootfs.sfs "$tmp/a.sfs" >/dev/null 2>&1
unsquashfs -no-progress -d "$tmp/r" "$tmp/a.sfs" etc root home opt usr/lib/fanus usr/lib/initcpio/install/fanus-gecmis usr/bin/checkupdates usr/lib/os-release usr/lib/systemd/system usr/share/applications usr/share/{fanus,sddm,wayland-sessions,fonts/fanus,ca-certificates} var/lib/pacman/local var/log usr/bin/Xorg >/dev/null 2>&1
R="$tmp/r" P="$tmp/r/var/lib/pacman/local"
ok "sistem dosyaları açıldı" test -d "$P"
if [[ $profil == yayin ]]; then yok "Claude yok" compgen -G "$P/claude-*"; else for x in claude-desktop claude-code mpv; do ok "$x" compgen -G "$P/$x-*"; done; ok "müzik uygulaması" test -s "$R/usr/share/applications/local.kplay.Music.desktop"; ok "dock'ta Claude" grep -q com.anthropic.Claude "$R/etc/skel/.config/fanusshell/dock.json"; yok "Claude hesabı ya da anahtarı yok" compgen -G "$R/etc/skel/.claude*"; fi
ok "ccr-ca dosyası yok" test -z "$(find "$R" -name 'ccr-ca*')"
yok "vekil ya da anahtar sızmıyor" grep -rIlE 'proxy-injected|127\.0\.0\.1:4[0-9]{4}|sk-ant-|ghp_[A-Za-z0-9]{20}' "$R/etc" "$R/root" "$R/home" "$R/var/log" "$R/usr/lib/fanus"
for u in sddm NetworkManager bluetooth fanus-ekran; do ok "$u etkin" bash -c "find '$R/etc/systemd/system' -name '$u.service' -o -name display-manager.service -lname '*$u*' | grep -q ."; done
ok "Xorg var (SDDM için)" test -e "$R/usr/bin/Xorg"
yok "Calamares yok" compgen -G "$P/*calamares*"
ok "kurucumuz var" test -x "$R/usr/lib/fanus/kur"
for d in fener mercan derin gece buzul pencere; do ok "giriş renkleri $d" grep -E "^primary=#[0-9a-fA-F]{6}$" "$R/usr/share/fanus/giris/$d.conf"; done
ok "kimlik" grep -x ID=fanus "$R/etc/os-release"; yok "os-release bağlantı değil" test -L "$R/etc/os-release"
ok "root kilitli" grep -E '^root:!' "$R/etc/shadow"; ok "canlı kullanıcı evi" test -e "$R/home/fanus/.config/hypr/user.lua"
yok "skel canlı ayarı içermez" grep -q kurucu "$R/etc/skel/.config/hypr/user.lua"
for f in Fanusshell/scripts/fanusshell Fanusshell/scripts/wallpaper.sh; do ok "çalıştırılabilir: $f" test -x "$R/etc/skel/$f" -a -x "$R/home/fanus/$f"; done
for f in kur kurucu kilit kurulum-basi kurulum-sonu ekran-ayari masaustu-kur masaustu-gorunum merkez merkez-is manzara manzara-yaz manzara-sistem acilis geri-don gecmis-ac kitty-renk.py anahtar-onar giris-klavye; do ok "çalıştırılabilir: $f" test -x "$R/usr/lib/fanus/$f"; done
for x in limine-mkinitcpio-hook limine-snapper-sync snap-pac grub; do ok "kurulum paketi $x" compgen -G "$R/usr/share/fanus/paketler/$x-*.zst"; done
ok "parola penceresi öne gelir" grep -qF 'title = "^Fanus: .*$"' "$R/etc/skel/.config/hypr/user.lua"
ok "Merkez iş sürerken uyutmaz" grep -q "what=idle:sleep:handle-lid-switch" "$R/usr/share/fanus/merkez/shell.qml"
for d in $(sed -nE 's/^[^#]*=(.*\.desktop)$/\1/p' "$R/etc/xdg/sway-mimeapps.list" | sort -u); do ok "dosya türü programı: ${d%.desktop}" test -s "$R/usr/share/applications/$d"; done
ok "depo adı fanus" bash -c 'grep -qx "\[fanus\]" "$1" && ! grep -q "^\[cachyos\]" "$1"' _ "$R/etc/pacman.conf"
for f in usr/lib/initcpio/install/fanus-gecmis usr/lib/systemd/system/fanus-gecmis.service usr/lib/systemd/system/fanus-acilis-menu.path; do ok "$f" test -s "$R/$f"; done
ok "depo servisi açık" test -L "$R/etc/systemd/system/sockets.target.wants/fanus-depo.socket"
for f in usr/lib/fanus/depo etc/boot/hooks/post.d/50-fanus-ad; do ok "çalıştırılabilir: $f" test -x "$R/$f"; done
ok "Realtek Wi-Fi ayarı" grep -q '^options rtw88_pci disable_aspm=y' "$R/etc/modprobe.d/fanus-wifi.conf"
ok "Fanus Merkez var" test -s "$R/usr/share/fanus/merkez/shell.qml"
ok "Merkez güncellemelere bakabilir" test -x "$R/usr/bin/checkupdates"
for m in $(sed -nE 's/^MASAUSTU = \((.*)\).*/\1/p' "$R/usr/lib/fanus/kur" | tr -d '",'); do
  [[ $m == hypr || $m == kde || $m == umbriel || $m == mango ]] || ok "önizleme: $m" test -s "$R/usr/share/fanus/kurucu/onizleme/$m.webp"; done
for m in fener mercan derin gece buzul pencere; do ok "GRUB teması: $m" test -s "$R/usr/share/fanus/grub/$m/theme.txt"; ok "renkler: $m" test -s "$R/usr/share/fanus/renk/$m/colors.json"; done
yok "imza gevşetilmemiş" grep -E '^SigLevel.*(Never|TrustAll)' "$R/etc/pacman.conf"
b=$(stat -c %s "$iso"); echo "  boyut  $((b/1048576)) MiB"; ((b < 2147483648)) && echo "  tamam  GitHub sınırının altında" || { echo "  UYARI  GitHub'ın 2 GiB sınırını aşıyor"; [[ $profil == yayin ]] && hata=1; }
exit $hata
