# Fanus OS tasarımı

Durum: onaylandı ("Tamam deneyelim"). Tarih: 2026-12-29.
Görünüm taslağı: https://claude.ai/artifact/K2VFv8FSJhL7jK73mvY5QA

## Amaç

Arch tabanlı, kendi kimliği olan, internette yayınlanacak bir işletim sistemi. İlk kullanıcısı sahibi: Lenovo IdeaPad 81MV (Pentium 5405U, UHD 610), günlük masaüstü Hyprland, kod yazıyor, şu an CachyOS kullanıyor.

**Başarı:** USB'den açılır, taslaktaki gibi kurulur, yeniden başlayınca kendi açılış menüsü, animasyonu, giriş ekranı ve masaüstüyle gelir. Bakan kişi "hazır bir sistemin adı değiştirilmiş" demez.

**Başarısızlık sayılır:** kurulumun yanlış diski silmesi, güncellemeyle açılmayan sistem, zayıf bilgisayarda takılan arayüz, abartılı kurulum.

**Kapsam dışı:** kendi çekirdeğimiz, 32 bit ve ARM, bütün Arch paketlerini kendimiz barındırmak.

## Kullanıcının kararları

- Kurulum Pop!_OS gibi özenli ama abartısız; tıklama ve kaydırmalarda animasyon.
- CachyOS'un sunduğu bütün masaüstleri seçilebilir. Hyprland'de kendi Fanusshell'i kullanılır, GNOME ve KDE'nin ayrı Fanus teması olur.
- Kurucuda her masaüstünün farklı bir önizlemesi olur. Görüntüleri biz üretiriz, CachyOS'unkiler kullanılmaz (telif).
- Kendine özel duvar kâğıtları, uygulamalar, önyükleyici temaları ve Plymouth.
- İki ISO: kişisel olanda Claude, yayınlananda Claude yok ama özgün uygulamalar var.
- Çekirdek seçimi bize bırakıldı.

## Yaklaşımlar

| Yol | Artısı | Eksisi |
|---|---|---|
| **Arch + CachyOS depoları (seçilen)** | Çekirdek, kurucu ve anlık görüntü araçları hazır | CachyOS'a bağımlılık |
| Saf Arch + kendi depomuz | Tam bağımsız | Her paketi derleyip güncel tutmak gerekir |
| CachyOS ISO'sunu değiştirmek | En hızlı ilk sonuç | Marka temizliği, "alıp geçmişler" görüntüsü |

Bundan sonraki kararlar aksi yazmadıkça bizim önerimizdir; hepsi değiştirilebilir.

## Sistem

- **Paketler:** Arch `core` ve `extra`, CachyOS'un genel `x86_64` deposu. v3 depoları kullanılmaz: 5405U'nun AVX2 desteği kaynaklarda çelişkili ve yayın her 64 bit işlemcide açılmalı.
- **Çekirdek:** `linux-cachyos`; yedek olarak `linux-cachyos-lts`.
- **Kimlik:** `/etc/os-release` içinde `ID=fanus`, `ID_LIKE=arch` (Fanusshell'in `deps.sh` dosyası bunu Arch sayar). Kendi adı, logosu ve Hakkında ekranı. Arch ve CachyOS tabanı ile lisanslar Hakkında ekranında yazar.
- **Disk:** Btrfs, Snapper ile her güncellemeden önce anlık görüntü.
- **Kabuk:** Fanusshell'in starship istemi kurulur (bash, zsh, fish). Fanusshell'in eski adı "fishy"dir; o yapılandırma bugünkü Fanusshell'in kendisidir. Depoda fish kabuğu için ayrı bir ayar dosyası yok.
- **Güncelleme:** `pacman -Syu`. Fanus paketleri (tema, uygulama, kurucu) GitHub Releases üzerindeki küçük, imzalı bir pacman deposundan gelir.
- **Giriş ekranı:** Fanusshell'in SDDM teması. Yalnızca GNOME, ekran kilidi GDM istediği için GDM ile gelir.

## Masaüstleri

Kurulumda biri seçilir, diğerleri sonradan Fanus Merkez'den eklenir. Ortak dil: aynı duvar kâğıtları, duvar kâğıdından üretilen renkler (matugen), Rubik yazı tipi, yuvarlak pencereler, fanus simgeli başlatıcı.

**Tam Fanus teması (düzen, kabuk, renkler):**

- **Hyprland (varsayılan):** Fanusshell. Zayıf ekran kartında bulanıklık kapalı başlar.
- **GNOME:** Fanus kabuk teması, libadwaita renkleri, altta dock.
- **KDE Plasma:** Fanus genel teması, renk şeması, yüzen görev çubuğu.

**Fanus renkleri (renkler, duvar kâğıdı, yazı tipi, çubuk düzeni):** COSMIC, Cinnamon, Budgie, Xfce, MATE, LXQt, LXDE, Niri, Umbriel, MangoWM, Sway, Wayfire, i3, Qtile.

Liste, CachyOS kurucusunun (`cachyos-calamares-next` 3.4.2-16) 17 masaüstüyle aynıdır. Ayar dosyalarını CachyOS'tan kopyalamayız, kendimiz yazarız.

**Önizlemeler:** Sabit görüntü değil, kısa hareketli önizleme (kullanıcının kararı): 4-5 saniye, 30 FPS, sessiz, döngülü. Kendi temamızla açtığımız masaüstlerinin gerçek kayıtları (`kurucu/onizleme`) kullanılır; kaydı olmayanlar çizimle gösterilir. Yalnızca görünür olanlar oynar; "hareketi azalt" açıksa ilk kare durur.

**Yayın kuralı:** Bir masaüstü, kendi temamızla açıldığı görülmeden kurucuda görünmez; ilk herkese açık sürümden önce hepsi sanal makinede ayrıca kurulup denenir. 30 Aralık itibarıyla: Hyprland, GNOME ve KDE kurulu sistemde denendi; COSMIC, Budgie, Xfce, MATE, LXQt, LXDE, Niri, Sway, Wayfire, i3 ve Qtile ekransız ortamda açılıp kaydedildi; Cinnamon, MangoWM ve Umbriel denenmedi ve listede yok. 17'si aynı anda değil, hazır oldukça eklenir.

**ISO boyutu:** Paket listelerinden hesaplanan indirme boyutu Hyprland ile yaklaşık 1,7 GiB, üçü birlikte 2,1 GiB. GitHub Releases'ta dosya başına sınır 2 GiB. Bu yüzden Hyprland internetsiz kurulur, diğer masaüstleri kurulum sırasında indirilir. Son boyut ilk derlemede ölçülür.

## Kurulum

Adımlar: dil, klavye, disk, hesap, masaüstü, görünüm, özet, kurulum, bitti. Canlı oturumda Fanusshell masaüstü açılır, kurucu pencere ortadadır, "Kurmadan dene" pencereyi kapatır.

- **Arayüz:** Kendi kurucumuz (GTK4 + WebKitGTK penceresi, taslakla aynı `kurucu/index.html`). Animasyonlar "hareketi azalt" ayarına uyar.
- **Disk işleri:** `sfdisk`, `ntfsresize`, `cryptsetup`, `mkfs.btrfs` gibi standart araçlar. Özet onaylanana kadar diske yazılmaz. Silinecek disk adı ve boyutuyla gösterilir.
- **Calamares yok.** Kullanıcının isteğiyle ("Calamares yerine sen kurulum ekranı yap") baştan kendi kurucumuz kullanılır. Yetki isteyen işleri küçük ve ayrı bir program (`/usr/lib/fanus/kur`) yapar.
- **"Windows'un yanına kur"** ayrı testlerini geçmeden yayınlanmaz.
- **Hata olursa:** kurulum durur, ne olduğu düz bir cümleyle yazılır, günlük USB'ye kaydedilebilir.

## Açılış

- **Limine (varsayılan)** ve **GRUB:** Fanus teması, eski anlık görüntülerden açılış.
- **systemd-boot:** seçilebilir, yalnızca UEFI; tema desteklemez, son beş anlık görüntüyü menüde gösterir.
- **GRUB ve systemd-boot menüsünü** `/usr/lib/fanus/acilis` yazar. Çekirdek güncellenince eskisi, onu isteyen bir dönüş noktası durdukça `/boot/eski/<sürüm>` içinde saklanır. Seçilen nokta salt okunur açılır, üstüne bellekte bir yazma katmanı konur; kalıcı dönüşü `geri-don` yapar ve bugünkü hali `@_onceki` olarak saklar.
- **Plymouth:** açılış ilerledikçe dolan fanus. Şifreli diskte parola ekranı aynı görünümdedir.

## Özgün uygulamalar

- **Fanus Merkez:** ilk açılışta karşılama, güncelleme, dönüş noktaları, masaüstü ekleme. Ayrı düşünülen "Fanus Zaman" bunun "Geri dön" sayfası oldu; iki pencere gereksizdi.
- **Fanus Müzik:** `kplay-gui`. Sesi YouTube'dan aldığı için yalnızca kişisel ISO'da.

Fanus Merkez bütün masaüstlerinde çalışır, Türkçe ve İngilizcedir.

## Duvar kâğıtları

Fener, Mercan, Derin deniz, Gece limanı, Buzul, Pencere. Hepsi `araclar/manzara.py` ile üretilen özgün çizimler, 2560x1440. Her birinin rengi ayrı, her birinde küçük turuncu bir balık saklı. Kurulumdan sonra Fanus Merkez'in "Görünüm" sayfasından değişir.

## İki sürüm

Tek tarif, iki profil. Kişisel profil, yayın profiline şunları ekler: `claude-desktop`, `claude-code` (CachyOS deposunda var; Arch için resmî destek görünmüyor), Fanus Müzik, `git`, `base-devel`, `code`. Hiçbir ISO'ya hesap, anahtar veya parola konmaz. Yayın derlemesi, kişisel paketlerden biri içindeyse hata verip durur.

## Test

- Her derleme: ISO sanal makinede açılır, temiz kurulum yapılır, kurulan sistem açılır.
- Kurucu: UEFI ve BIOS, şifreli ve şifresiz, Windows bölümlü disk, yetersiz alan.
- Gerçek bilgisayar: Wi-Fi (muhtemelen RTL8821CE), ses, parlaklık, uyku. Bunu yalnızca sahibi deneyebilir; kurulumdan önce yedek alınır.

## Yapım sırası

1. Açılan ve kurulan Hyprland ISO'su, iki profil.
2. Kimlik: önyükleyici temaları, Plymouth, SDDM, duvar kâğıtları.
3. Kendi kurucumuz.
4. GNOME ve KDE temaları, sonra diğer 14 masaüstü gruplar halinde.
5. Fanus Merkez ve Fanus Zaman.
6. GitHub'da ilk herkese açık sürüm.

Her aşamanın kendi planı olur ve sonunda denenebilir bir ISO çıkar.

## Yapana bırakılanlar

Dosya düzeni, uygulamaların programlama dili, tema dosyalarının ayrıntıları, animasyon süreleri.
