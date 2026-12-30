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
    bash "$L/kurulum-basi" "$tmp/k" && echo 'deniz:x:1000:1000::/home/deniz:/bin/bash' >>"$tmp/k/etc/passwd" && FANUS_LSPCI="00:02.0 0300: 8086:3ea1" bash "$L/kurulum-sonu" "$tmp/k"
}
K="$tmp/k/home/deniz/.config/hypr/keyboard.lua"
kur tr f tr_TR.UTF-8
ok "Türkçe F" grep -x 'return { layout = "tr", variant = "f" }' "$K"
for f in etc/sddm.conf.d/canli.conf etc/sudoers.d/canli etc/mkinitcpio.conf.d/archiso.conf home/fanus; do yok "kalıntı yok: $f" test -e "$tmp/k/$f"; done
yok "canlı kullanıcı yok" grep -w fanus "$tmp/k/etc/passwd" "$tmp/k/etc/shadow" "$tmp/k/etc/group" "$tmp/k/etc/gshadow"
ok "diğer üyeler kalır" grep -x "video:x:985:a,b" "$tmp/k/etc/group"
ok "zayıf kartta bulanıklık kapalı" grep -x '    blur = false,' "$tmp/k/home/deniz/.config/hypr/look.lua"
once="$(cd "$tmp/k" && find . -type f -exec sha256sum {} + | sort)"; FANUS_LSPCI="00:02.0 0300: 8086:3ea1" bash "$L/kurulum-sonu" "$tmp/k"
ok "ikinci çalıştırma aynı sonuç" test "$once" = "$(cd "$tmp/k" && find . -type f -exec sha256sum {} + | sort)"
kur us "" en_US.UTF-8; ok "ABD klavyesi" grep -x 'return { layout = "us", variant = "" }' "$K"; ok "giriş ekranı İngilizce" grep -x lang=en "$tmp/k/usr/share/sddm/themes/fanusshell/theme.conf.user"
kur 'tr"; os.execute("x' "" tr_TR.UTF-8; ok "bozuk düzen koda dönüşmez" grep -x 'return { layout = "tr", variant = "" }' "$K"
# Seçilen manzara
mkdir -p "$tmp/k/home/deniz/.local/state/fanusshell" "$tmp/k/usr/share/fanus/giris" "$tmp/k/usr/share/backgrounds/fanus" "$tmp/k/usr/share/plymouth/themes/fanus-mercan"
printf '[General]\nprimary=#abc\nlang=tr\n' >"$tmp/k/usr/share/fanus/giris/mercan.conf"; echo resim >"$tmp/k/usr/share/backgrounds/fanus/mercan.jpg"
FANUS_DUVAR=mercan FANUS_LSPCI="00:02.0 0300: 8086:3ea1" bash "$L/kurulum-sonu" "$tmp/k"
ok "masaüstü resmi" test "$(readlink "$tmp/k/home/deniz/.local/state/fanusshell/current-wallpaper")" = /home/deniz/.local/share/fanusshell/wallpapers/mercan.jpg
ok "giriş ekranı renkleri" grep -x 'primary=#abc' "$tmp/k/usr/share/sddm/themes/fanusshell/theme.conf.user"; ok "açılış animasyonu" grep -x 'Theme=fanus-mercan' "$tmp/k/etc/plymouth/plymouthd.conf"
FANUS_DUVAR='../x' FANUS_LSPCI="x" bash "$L/kurulum-sonu" "$tmp/k"; ok "geçersiz manzara yok sayılır" grep -x 'Theme=fanus-mercan' "$tmp/k/etc/plymouth/plymouthd.conf"
yok "kök dosya sisteminde :? tuzağı yok" grep -F ':?}' "$L/kurulum-basi" "$L/kurulum-sonu"
# Açılış menüsündeki ad: sürüm kendiliğinden gelir, dosyanın kalanına dokunulmaz, ikinci çalıştırma bir şey değiştirmez
printf '%s\n' 'timeout: 5' '/+Fanus OS' 'comment: machine-id=x' '  //linux-cachyos' '  comment: Kernel version: 7.3.9-1-cachyos' '  comment: kernel-id=linux-cachyos ' '  path: boot():/x/linux-cachyos/vmlinuz#ab' '  //linux-cachyos-lts' '  comment: Kernel version: 6.18.3-2-cachyos-lts' '  comment: kernel-id=linux-cachyos-lts' '/Windows' '  protocol: efi' >"$tmp/l.conf"
cp "$tmp/l.conf" "$tmp/l0"; H="$kok/profil/ortak/airootfs/etc/boot/hooks/post.d/50-fanus-ad"; FANUS_LIMINE="$tmp/l.conf" "$H"
ok "menüde Fanus OS ve sürüm" grep -qx "  //Fanus OS 7.3.9" "$tmp/l.conf"; ok "lts ayrı görünür" grep -qx "  //Fanus OS 6.18.3 lts" "$tmp/l.conf"
ok "çekirdek yolu ve kimliği aynı" bash -c 'cmp <(grep -E "path:|kernel-id|Windows|efi|timeout" "$1") <(grep -E "path:|kernel-id|Windows|efi|timeout" "$2")' _ "$tmp/l.conf" "$tmp/l0"
cp "$tmp/l.conf" "$tmp/l1"; FANUS_LIMINE="$tmp/l.conf" "$H"; ok "ikinci kez aynı" cmp "$tmp/l.conf" "$tmp/l1"
D="$kok/profil/ortak/airootfs/usr/lib/fanus/depo"; d() { printf "GET %s HTTP/1.1\r\nHost: x\r\n\r\n" "$1" | "$D"; }
ok "depo listesi yönlenir" grep -q "Location: https://mirror.cachyos.org/repo/x86_64/cachyos/cachyos.db.sig" <(d /fanus.db.sig); ok "paket yönlenir" grep -q "cachyos/linux-cachyos-7.3.9-1-x86_64.pkg.tar.zst" <(d /linux-cachyos-7.3.9-1-x86_64.pkg.tar.zst)
ok "Türkçe dilde x harfli paket" bash -c 'locale -a | grep -qi "^tr_TR.utf-\?8$" || { echo "tr_TR yok"; exit 1; }; export LC_ALL=tr_TR.UTF-8 LANG=tr_TR.UTF-8; printf "GET /linux-qwx.pkg.tar.zst HTTP/1.1\r\n\r\n" | "$1" | grep -q "cachyos/linux-qwx.pkg"' _ "$D"
yok "depo başka adrese yönlenmez" grep -E '^Location: ' <(for y in "/a%0d%0aLocation: http" //kotu.example/x "/../../x" "http://kotu.example/y" '/a"b' /; do d "$y"; done | grep -v "^Location: https://mirror.cachyos.org/repo/x86_64/cachyos/[^/]*$(printf '\r')$")
# GRUB ve systemd-boot: dosyaları ve menüyü yazan betik (sahte kök, sahte mkinitcpio)
acilis_dene() { # acilis_dene <tür> -> $tmp/a-<tür>
    K="$tmp/a-$1"; mkdir -p "$K"/{etc/fanus,etc/kernel,boot,usr/lib/modules/7.3.9-1-cachyos,usr/lib/modules/6.18.3-2-cachyos-lts}; echo "$1" >"$K/etc/fanus/acilis"; echo "root=UUID=k rootflags=subvol=/@ rw quiet splash" >"$K/etc/kernel/cmdline"
    echo linux-cachyos >"$K/usr/lib/modules/7.3.9-1-cachyos/pkgbase"; echo linux-cachyos-lts >"$K/usr/lib/modules/6.18.3-2-cachyos-lts/pkgbase"; for v in "$K"/usr/lib/modules/*; do echo yeni >"$v/vmlinuz"; done
    calistir_acilis "$K"; }
printf '#!/bin/sh\n[ -z "$BOZUK" ] || exit 1\necho "$2" >"$4"\n' >"$tmp/mk"; chmod +x "$tmp/mk"
calistir_acilis() { FANUS_KOK="$1" FANUS_MKINITCPIO="$tmp/mk" FANUS_BOOT_UUID=AB-12 bash "$kok/profil/ortak/airootfs/usr/lib/fanus/acilis" "${@:2}"; }
acilis_dene grub; G="$tmp/a-grub"; acilis_dene systemd; S="$tmp/a-systemd"
ok "GRUB menüsü: ilk satır ana çekirdek" bash -c 'grep "^menuentry" "$1" | head -1 | grep -q "Fanus OS 7.3.9.\? "' _ "$G/boot/grub/grub.cfg"
ok "GRUB: çekirdek satırı ve bölüm" grep -q "linux /vmlinuz-linux-cachyos root=UUID=k rootflags=subvol=/@ rw quiet splash" "$G/boot/grub/grub.cfg"
ok "systemd-boot girişleri" grep -qx "title   Fanus OS 6.18.3 lts" "$S/boot/loader/entries/fanus-linux-cachyos-lts.conf"; ok "systemd-boot varsayılanı ana çekirdek" grep -qx "default fanus-linux-cachyos.conf" "$S/boot/loader/loader.conf"
yok "menülerde CachyOS adı yazmaz" grep -rhE "^menuentry.*cachyos|^title.*cachyos" "$G/boot" "$S/boot"
mv "$G/usr/lib/modules/6.18.3-2-cachyos-lts" "$tmp/lts"; calistir_acilis "$G"; yok "kaldırılan çekirdek menüden ve diskten gider" bash -c 'grep -q lts "$1/grub/grub.cfg" || ls "$1" | grep lts' _ "$G/boot"
cp -r "$G/boot" "$tmp/once"; echo daha-yeni >"$G/usr/lib/modules/7.3.9-1-cachyos/vmlinuz"; yok "initramfs üretilemezse hata verir" env BOZUK=1 FANUS_KOK="$G" FANUS_MKINITCPIO="$tmp/mk" FANUS_BOOT_UUID=AB-12 bash "$kok/profil/ortak/airootfs/usr/lib/fanus/acilis"; ok "ve eski açılış dosyaları olduğu gibi kalır" cmp "$tmp/once/vmlinuz-linux-cachyos" "$G/boot/vmlinuz-linux-cachyos"
mkdir "$tmp/bos-l"; ok "Limine kurulumunda hiçbir şey yapmaz" env FANUS_KOK="$tmp/bos-l" bash "$kok/profil/ortak/airootfs/usr/lib/fanus/acilis"
# Dönüş noktaları menüde: güncellemeden önceki çekirdek, onu isteyen nokta durdukça saklanır
N="$S/.snapshots"; nokta() { mkdir -p "$1/.snapshots/$2/snapshot/usr/lib/modules/$3"; echo linux-cachyos >"$1/.snapshots/$2/snapshot/usr/lib/modules/$3/pkgbase"; printf '<snapshot>\n<date>2026-12-30 11:08:56</date>\n<description>pacman -Syu "x"; $(y) %s</description>\n' "'z'" >"$1/.snapshots/$2/info.xml"; }
echo LANG=tr_TR.UTF-8 >"$G/etc/locale.conf"; for r in "$G" "$S"; do nokta "$r" 1 7.3.9-1-cachyos; nokta "$r" 2 7.3.9-1-cachyos; nokta "$r" 3 5.0.0-1-cachyos; calistir_acilis "$r"; done
ok "GRUB alt menüsü" grep -q "^submenu 'Eski bir güne dön'" "$G/boot/grub/grub.cfg"; ok "nokta doğru yerden açılır" grep -q "rootflags=subvol=/@/.snapshots/2/snapshot rw quiet splash fanus.gecmis=2" "$G/boot/grub/grub.cfg"
yok "çekirdeği kalmamış nokta gösterilmez" grep -rq "gecmis=3" "$G/boot" "$S/boot"; yok "açıklama menüyü bozamaz" bash -c "grep menuentry \"$G/boot/grub/grub.cfg\" | grep -E '[\"\$();]x|\\\$\\('"; ok "ilk satır yine ana sistem" bash -c 'grep -E "^(menuentry|submenu)" "$1" | head -1 | grep -q 7.3.9' _ "$G/boot/grub/grub.cfg"
for r in "$G" "$S"; do mv "$r/usr/lib/modules/7.3.9-1-cachyos" "$r/usr/lib/modules/7.4.0-1-cachyos"; echo cok-yeni >"$r/usr/lib/modules/7.4.0-1-cachyos/vmlinuz"; calistir_acilis "$r"; done
sed -i 's|pacman -Syu.*</desc|G\&#xFC;ncellemeden \&#xF6;nce \&#x131;ş\&#x131;ğı aç\&#x27; }</desc|' "$G/.snapshots/2/info.xml"; calistir_acilis "$G" menu; ok "Türkçe açıklama bozulmaz" grep -q "Güncellemeden önce ışığı aç'" "$G/boot/grub/grub.cfg"
ok "eski çekirdek saklandı" test -s "$G/boot/eski/7.3.9-1-cachyos/vmlinuz" -a -s "$G/boot/eski/7.3.9-1-cachyos/initramfs.img"; ok "nokta eski çekirdekle açılır" grep -q "linux /eski/7.3.9-1-cachyos/vmlinuz .*gecmis=2" "$G/boot/grub/grub.cfg"; ok "systemd-boot da" grep -q "/eski/7.3.9-1-cachyos/vmlinuz" "$S/boot/loader/entries/fanus-gecmis-00.conf"
ok "ana giriş yeni çekirdek" grep -q "Fanus OS 7.4.0" "$G/boot/grub/grub.cfg"; mv "$G/.snapshots/1" "$G/.snapshots/2" "$tmp/"; calistir_acilis "$G" menu; yok "istenmeyen eski çekirdek silinir" test -d "$G/boot/eski/7.3.9-1-cachyos"; yok "nokta kalmayınca alt menü kalkar" grep -q submenu "$G/boot/grub/grub.cfg"
# Türkçe dil: glibc [a-z] aralığı i, q, w ve x harflerini kapsamaz. Kurulum canlı oturumun Türkçe diliyle çalışır.
if locale -a 2>/dev/null | grep -qi '^tr_TR'; then
    export LC_ALL=tr_TR.UTF-8; kur it "" tr_TR.UTF-8; ok "Türkçe dilde İtalyanca klavye" grep -qx 'return { layout = "it", variant = "" }' "$tmp/k/home/deniz/.config/hypr/keyboard.lua"
    for m in fener mercan derin gece buzul pencere; do
        mkdir -p "$tmp/k/home/deniz/.local/state/fanusshell" "$tmp/k/usr/share/backgrounds/fanus" "$tmp/k/usr/share/plymouth/themes/fanus-$m"; echo resim >"$tmp/k/usr/share/backgrounds/fanus/$m.jpg"
        FANUS_DUVAR=$m FANUS_LSPCI="x" bash "$L/kurulum-sonu" "$tmp/k"; ok "Türkçe dilde manzara: $m" grep -qx "Theme=fanus-$m" "$tmp/k/etc/plymouth/plymouthd.conf"
    done; unset LC_ALL
else echo "  HATA   tr_TR yerel ayarı kurulu değil, Türkçe dil testi yapılamadı"; hata=1; fi
for f in "$L"/*; do head -n1 "$f" | grep -q bash || continue; ! grep -qE '\[\^?([0-9_]*)?(a-z|A-Z)' "$f" || ok "harf aralığı LC_ALL=C ile: ${f##*/}" grep -q 'LC_ALL=C' "$f"; done
exit $hata
