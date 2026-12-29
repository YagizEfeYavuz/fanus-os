# Fanus OS

[English](README.md) · **Türkçe**

Arch tabanlı, masaüstü [Fanusshell](https://github.com/YagizEfeYavuz/Fanusshell) (Hyprland) olan bir Linux dağıtımı. Çekirdeği ve bazı araçları CachyOS'un genel `x86_64` deposundan alır.

**Durum: ilk deneme sürümü.** Önemli verin olan bir bilgisayara kurma.

## Denemek

1. ISO'yu en az 4 GB'lık bir USB belleğe yaz (Ventoy, balenaEtcher ya da `dd`). Bellekteki her şey silinir.
2. Bilgisayarı USB'den başlat. Secure Boot kapalı olmalı.
3. Masaüstü kendiliğinden açılır. Kurucuyu kapatıp önce deneyebilirsin: Wi-Fi, ses, parlaklık ve uykuya bak.

Ekran gelmezse açılış menüsünden "güvenli grafik" satırını seç.

## Kurmak

**Önce yedek al.** Diskin tamamını seçersen üzerindeki her şey silinir ve geri gelmez. Kurulum internet istemez.

## ISO derlemek

Arch tabanlı bir sistemde, `[cachyos]` deposu ekliyken:

```bash
sudo pacman -S --needed archiso hyprland starship rsync jq git
sudo ./derle.sh yayin
```

ISO `out/` klasörüne çıkar. `kisisel` profili ek olarak Claude ve geliştirme araçlarını kurar.

## Test

```bash
for t in compose ekran skel kurulum; do sudo bash tests/test_$t.sh; done
sudo bash tests/test_iso.sh out/<iso> yayin
```

`tests/vm.py` ISO'yu QEMU'da açar.

## Henüz olmayanlar

Hyprland dışındaki masaüstleri, animasyonlu kurucu, açılış teması ve Plymouth, Fanus Merkez ve Fanus Zaman, NVIDIA'nın kendi sürücüsü, Secure Boot.
