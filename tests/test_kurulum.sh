#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
L="$kok/profil/ortak/airootfs/usr/lib/fanus"
kur() { # $1 düzen, $2 çeşit, $3 LANG
    rm -rf "$tmp/k"; mkdir -p "$tmp/k"/{etc/{sddm.conf.d,sudoers.d,X11/xorg.conf.d,mkinitcpio.conf.d,default},home/{fanus,deniz/.config/hypr},boot,usr/lib/fanus,usr/share/sddm/themes/fanusshell}
    printf 'root:x:0:0::/root:/bin/bash\nfanus:x:1000:1000::/home/fanus:/bin/bash\n' >"$tmp/k/etc/passwd"
    printf 'root:!*:1::::::\nfanus::1::::::\n' >"$tmp/k/etc/shadow"; printf 'root:x:0:\nwheel:x:998:fanus\nvideo:x:985:a,fanus,b\naudio:x:996:a,fanus\nfanus:x:1000:\n' >"$tmp/k/etc/group"; printf 'root:::\nwheel:!::fanus\nfanus:!::\n' >"$tmp/k/etc/gshadow"
    touch "$tmp/k/etc/sddm.conf.d/canli.conf" "$tmp/k/etc/sudoers.d/canli" "$tmp/k/etc/mkinitcpio.conf.d/archiso.conf"; cp "$L/ekran-ayari" "$tmp/k/usr/lib/fanus/"
    printf 'Section "InputClass"\n    Option "XkbLayout" "%s"\n    Option "XkbVariant" "%s"\nEndSection\n' "$1" "$2" >"$tmp/k/etc/X11/xorg.conf.d/00-keyboard.conf"
    echo "LANG=$3" >"$tmp/k/etc/locale.conf"; printf '[General]\nlang=tr\n' >"$tmp/k/usr/share/sddm/themes/fanusshell/theme.conf.user"
    printf 'timeout: 5\n\ncomment: machine-id=abc\n/+CachyOS\n' >"$tmp/k/boot/limine.conf"; echo 'ESP_PATH="/boot"' >"$tmp/k/etc/default/limine"
    bash "$L/kurulum-basi" "$tmp/k" && echo 'deniz:x:1000:1000::/home/deniz:/bin/bash' >>"$tmp/k/etc/passwd" && FANUS_LSPCI="00:02.0 0300: 8086:3ea1" bash "$L/kurulum-sonu" "$tmp/k"
}
K="$tmp/k/home/deniz/.config/hypr/keyboard.lua"
kur tr f tr_TR.UTF-8
ok "Türkçe F" grep -x 'return { layout = "tr", variant = "f" }' "$K"
for f in etc/sddm.conf.d/canli.conf etc/sudoers.d/canli etc/mkinitcpio.conf.d/archiso.conf home/fanus; do yok "kalıntı yok: $f" test -e "$tmp/k/$f"; done
yok "canlı kullanıcı yok" grep -w fanus "$tmp/k/etc/passwd" "$tmp/k/etc/shadow" "$tmp/k/etc/group" "$tmp/k/etc/gshadow"
ok "diğer üyeler kalır" grep -x "video:x:985:a,b" "$tmp/k/etc/group"
ok "zayıf kartta bulanıklık kapalı" grep -x '    blur = false,' "$tmp/k/home/deniz/.config/hypr/look.lua"
ok "açılış menüsü adı" grep -x '/+Fanus OS' "$tmp/k/boot/limine.conf"; yok "CachyOS adı kalmaz" grep CachyOS "$tmp/k/boot/limine.conf"
once="$(cd "$tmp/k" && find . -type f -exec sha256sum {} + | sort)"; FANUS_LSPCI="00:02.0 0300: 8086:3ea1" bash "$L/kurulum-sonu" "$tmp/k"
ok "ikinci çalıştırma aynı sonuç" test "$once" = "$(cd "$tmp/k" && find . -type f -exec sha256sum {} + | sort)"
kur us "" en_US.UTF-8; ok "ABD klavyesi" grep -x 'return { layout = "us", variant = "" }' "$K"; ok "giriş ekranı İngilizce" grep -x lang=en "$tmp/k/usr/share/sddm/themes/fanusshell/theme.conf.user"
kur 'tr"; os.execute("x' "" tr_TR.UTF-8; ok "bozuk düzen koda dönüşmez" grep -x 'return { layout = "tr", variant = "" }' "$K"
if python3 -c 'import yaml' 2>/dev/null; then for f in "$kok"/profil/ortak/airootfs/usr/share/fanus/calamares/{settings.conf,modules/*.conf,branding/fanus/branding.desc}; do ok "yaml $(basename "$f")" python3 -c 'import sys,yaml; yaml.safe_load(open(sys.argv[1]))' "$f"; done; else echo "  ATLANDI yaml denetimi (python-yaml yok)"; fi
exit $hata
