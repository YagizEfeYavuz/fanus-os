#!/usr/bin/env bash
# mkarchiso, paketler kurulunca canlı sistemin içinde çalıştırır ve sonra siler.
set -euo pipefail
# Bu dosyaları paketler de getirir: paketler kurulduktan sonra yerlerine konur.
rm -f /etc/os-release
install -m644 /usr/share/fanus/os-release /etc/os-release
sed -i -E 's/^#(tr_TR.UTF-8|en_US.UTF-8)/\1/' /etc/locale.gen
locale-gen >/dev/null
ln -sf /usr/share/zoneinfo/Europe/Istanbul /etc/localtime
groupadd -f -r autologin
useradd -m -u 1000 -G wheel,video,audio,input,autologin -s /usr/bin/fish fanus
passwd -d fanus
passwd -l root
echo 'fanus ALL=(ALL:ALL) NOPASSWD: ALL' >/etc/sudoers.d/canli
chmod 440 /etc/sudoers.d/canli
h=/home/fanus/.config/hypr
# Canlı oturum: kurucu açılır, ekran kilitlenmez ve uyumaz.
cat >"$h/user.lua" <<'LUA'
hl.window_rule({ name = "fanus-kurucu", match = { class = "^(org\\.fanus\\.Kurucu)$" }, float = true, center = true, size = "1060 660" })
hl.on("hyprland.start", function() hl.exec_cmd("/usr/lib/fanus/kurucu") end)
LUA
printf 'general {\n    ignore_dbus_inhibit = false\n}\n' >"$h/hypridle.conf"
chown -R fanus:fanus /home/fanus
cat >/etc/systemd/system/fanus-ekran.service <<'UNIT'
[Unit]
Description=Fanus OS canlı oturum ekran ayarı
ConditionPathExists=/run/archiso
Before=display-manager.service
[Service]
Type=oneshot
ExecStart=/usr/lib/fanus/ekran-ayari /home/fanus
[Install]
WantedBy=graphical.target
UNIT
systemctl enable NetworkManager bluetooth sddm systemd-timesyncd fstrim.timer fanus-ekran
systemctl set-default graphical.target
gtk-update-icon-cache -q /usr/share/icons/hicolor 2>/dev/null || true
fc-cache -s
# Bu önbellekler derlemede güncellendi; ilk açılışta yeniden yapılıp beklenmesin.
ldconfig
journalctl --update-catalog >/dev/null 2>&1 || true
systemd-hwdb update
touch -r /usr /etc/.updated /var/.updated
