# Fanus OS

[English](README.md) · **Türkçe**

Arch tabanlı, masaüstü [Fanusshell](https://github.com/YagizEfeYavuz/Fanusshell) (Hyprland) olan bir Linux dağıtımı. Çekirdeği ve bazı araçları CachyOS'un genel `x86_64` deposundan alır.

**Durum: ilk deneme sürümü.** Önemli verin olan bir bilgisayara kurma.

## Denemek

1. ISO'yu en az 4 GB'lık bir USB belleğe yaz (Ventoy, balenaEtcher ya da `dd`). Bellekteki her şey silinir.
2. Bilgisayarı USB'den başlat. Secure Boot kapalı olmalı.
3. Masaüstü kendiliğinden açılır. "Kurmadan dene" deyip önce bakabilirsin: Wi-Fi, ses, parlaklık ve uykuya bak.

Ekran gelmezse açılış menüsünden "güvenli grafik" satırını seç.

## Kurmak

**Önce yedek al.** Seçtiğin diskin tamamı silinir ve geri gelmez; şimdilik Windows'un yanına kurma seçeneği yok.

Kurulum programı kendimizin: dil, klavye, disk, hesap, masaüstü, manzara, özet. Hyprland internetsiz kurulur; GNOME, KDE Plasma, COSMIC, Budgie, Xfce, MATE, LXQt, LXDE, Niri, Sway, Wayfire, i3 ve Qtile kurulum sırasında internetten iner. İstersen diski şifreler. Kurulum günlüğü `/var/log/fanus-kur.log` dosyasındadır.

**Giriş ekranı gelmezse** (açılış animasyonundan sonra ekran siyah kalırsa): bilgisayarı kapatıp aç. Tekrarlarsa açılış menüsünde `E` tuşuna bas, `splash` sözcüğünü sil ve F10 ile başlat. Sanal makinede eski bir deneme sürümünde 18 açılışın 2'sinde görüldü.

## İçinde ne var

- **Fanusshell** masaüstü, seçtiğin manzaranın renkleriyle; açılış menüsü, açılış animasyonu ve giriş ekranı aynı manzarayı kullanır.
- **Altı özgün manzara:** Fener, Mercan, Derin deniz, Gece limanı, Buzul, Pencere. Her birinde küçük turuncu bir balık saklı.
- **Fanus Merkez:** güncelleme, eski ana dönüş, başka masaüstü ekleme, manzara değiştirme.
- **Günlük programlar:** resim, PDF, video, metin, arşiv, hesap makinesi, disk ve sistem izleme.
- **Adlar:** açılış menüsünde çekirdek `Fanus OS <sürüm>`, güncellemede depo `fanus` diye görünür. Çekirdek ve bu depodaki paketler CachyOS'undur; değiştirilmeden onun aynasından gelir, onun anahtarıyla denetlenir.
- **fish** kabuğu: duvar kâğıdından gelen renkler, kendi çizdiğimiz simgeler. Kitty terminali aynı renkleri alır ve hafif şeffaftır. `yardim` yazınca kısaltmaları gösterir.
- Kurucuda ülke ve saat dilimi, 600 klavye düzeni. Latin harfi yazmayan klavyelere ABD düzeni eklenir (Alt + Shift).
- Saat ve paket anahtarları USB'den açılışta, masaüstü kurarken ve Fanus Merkez'den güncellerken kendiliğinden düzeltilir.
- Btrfs ve Snapper: her güncellemeden önce dönüş noktası. Sistem açılmazsa açılış menüsünden eski bir gün seç (Limine'de Snapshots, GRUB'da "Eski bir güne dön"), sonra Fanus Merkez'den kalıcı yap.
- Açılış yöneticisi: Limine (önerilen), GRUB ya da systemd-boot. Kurulumda disk adımının altında seçilir. systemd-boot tema desteklemez ve yalnızca UEFI'de çalışır.

## ISO derlemek

Arch tabanlı bir sistemde, `[cachyos]` deposu ekliyken:

```bash
sudo pacman -S --needed archiso hyprland starship rsync jq git fish matugen
sudo ./derle.sh yayin
```

ISO `out/` klasörüne çıkar. `kisisel` profili ek olarak Claude ve geliştirme araçlarını kurar.

## Test

```bash
for t in compose ekran skel kurulum temalar; do sudo bash tests/test_$t.sh; done
python3 tests/test_kur.py                 # kurucunun disk güvenliği
node tests/test_kurucu_ekrani.js          # kurucunun ekranı (playwright)
sudo bash tests/test_iso.sh out/<iso> yayin
```

`tests/vm.py` ISO'yu QEMU'da açar.

## Henüz olmayanlar

Windows'un yanına kurma, Cinnamon, MangoWM ve Umbriel (görünümleri yazıldı, denenmedi), NVIDIA'nın kendi sürücüsü, Secure Boot.

## Lisans

Bu depodaki kod, çizimler ve temalar [MIT](LICENSE) lisanslıdır. GRUB menüsünün yazı tipi Rubik'ten üretildi; onun lisansı [SIL Open Font License](profil/ortak/airootfs/usr/share/fanus/grub/OFL.txt). ISO'nun içindeki paketler (çekirdek, Hyprland, Firefox ve diğerleri) kendi lisanslarıyla gelir; metinleri kurulu sistemde `/usr/share/licenses` altındadır.
