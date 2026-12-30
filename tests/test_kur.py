#!/usr/bin/env python3
"""Kurucunun arka ucu: istek denetimi, disk seçimi ve üretilen dosyalar (diske yazmaz)."""
import importlib.machinery, importlib.util, os, sys, unittest
sys.dont_write_bytecode = True
os.environ["FANUS_YER"] = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../kurucu/yer.json")
yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../profil/ortak/airootfs/usr/lib/fanus/kur")
y = importlib.machinery.SourceFileLoader("kur", yol); kur = importlib.util.module_from_spec(importlib.util.spec_from_loader("kur", y)); y.exec_module(kur)
GB = 10**9
def disk(ad="sda", boyut=256*GB, **k): return {"name": ad, "path": f"/dev/{ad}", "size": boyut, "type": "disk", "ro": False, "rm": False, "model": "SSD", "serial": "S1", "tran": "sata", "ptuuid": "p1", "mountpoints": [None], "fstype": None, "parttypename": None, "children": [], **k}
def bolum(ad, fs=None, mp=None, tur=None, **k): return {"name": ad, "path": f"/dev/{ad}", "size": 10*GB, "type": "part", "fstype": fs, "mountpoints": [mp], "parttypename": tur, "children": [], **k}
IYI = {"dil": "tr", "klavye": "tr", "saat": "Europe/Istanbul", "disk": "/dev/sda", "kimlik": "/dev/sda|256000000000|S1|p1", "sifre": "", "ad": "Deniz Ak", "kullanici": "deniz", "parola": "a:b c'\"$", "bilgisayar": "fanus", "masaustu": "hypr", "duvar": "fener", "acilis": "limine"}

class Diskler(unittest.TestCase):
    def secilen(self, *d): return [x["yol"] for x in kur.uygun_diskler(list(d))]
    def test_bos_disk(self): self.assertEqual(self.secilen(disk()), ["/dev/sda"])
    def test_canli_usb_gizli(self): self.assertEqual(self.secilen(disk("sdb", children=[bolum("sdb1", "iso9660", "/run/archiso/bootmnt")]), disk()), ["/dev/sda"])
    def test_iso_yazili_usb_kendisi_bagli(self): self.assertEqual(self.secilen(disk("sdb", mountpoints=["/run/archiso/bootmnt"])), [])
    def test_derindeki_baglama(self): self.assertEqual(self.secilen(disk(children=[bolum("sda1", "crypto_LUKS", children=[bolum("dm-0", "ext4", "/mnt/x")])])), [])
    def test_takas_kullanan(self): self.assertEqual(self.secilen(disk(children=[bolum("sda1", "swap", "[SWAP]")])), [])
    def test_kucuk_ve_salt_okunur(self): self.assertEqual(self.secilen(disk(boyut=8*GB), disk("sdc", ro=True)), [])
    def test_disk_olmayan(self): self.assertEqual(self.secilen(disk("sr0", type="rom"), disk("zram0"), disk("loop0", type="loop")), [])
    def test_windows_gorulur(self): self.assertEqual(kur.uygun_diskler([disk(children=[bolum("sda1", "ntfs")])])[0]["icerik"], "windows")
    def test_bitlocker_windows_sayilir(self): self.assertEqual(kur.uygun_diskler([disk(children=[bolum("sda1", "BitLocker")])])[0]["icerik"], "windows")
    def test_linux_gorulur(self): self.assertEqual(kur.uygun_diskler([disk(children=[bolum("sda1", "btrfs")])])[0]["icerik"], "linux")
    def test_bos_gorulur(self): self.assertEqual(kur.uygun_diskler([disk()])[0]["icerik"], "bos")

class Istek(unittest.TestCase):
    def dene(self, **k): return kur.denetle({**IYI, **k}, [disk()])
    def test_gecerli(self): self.assertEqual(self.dene()["disk"], "/dev/sda")
    def test_disk_degismis(self):
        for k in ("/dev/sda|1|S1|p1", "/dev/sda|256000000000|BASKA|p1", ""): self.assertRaises(kur.Hata, self.dene, kimlik=k)
    def test_listede_olmayan_disk(self):
        for d in ("/dev/sdb", "/dev/sda1", "/dev/../dev/sda", ""): self.assertRaises(kur.Hata, self.dene, disk=d)
    def test_kullanici_adi(self):
        for k in ("root", "Deniz", "1a", "a b", "a;reboot", "", "-x", "sddm", "a"*33, "fanus\n", "çam"): self.assertRaises(kur.Hata, self.dene, kullanici=k)
        for k in ("deniz", "deniz_2", "a-b"): self.dene(kullanici=k)
    def test_bilgisayar_adi(self):
        for k in ("", "a b", "-a", "a-", "localhost", "a/b", "x"*64): self.assertRaises(kur.Hata, self.dene, bilgisayar=k)
    def test_parola(self):
        for k in ("", "abc", "abc\ndef"): self.assertRaises(kur.Hata, self.dene, parola=k)
        self.dene(parola="şifre 1")
    def test_disk_parolasi(self):
        self.assertRaises(kur.Hata, self.dene, sifre="kisa"); self.dene(sifre="uzun parola")
    def test_gercek_ad_passwd_bozmaz(self): self.assertEqual(self.dene(ad="A:B\nroot,x")["ad"], "ABrootx")
    def test_bilinmeyen_secenek(self):
        for k in ({"dil": "xx"}, {"klavye": "xx"}, {"duvar": "../x"}, {"masaustu": "olmayan"}): self.assertRaises(kur.Hata, self.dene, **k)
    def test_eksik_alan(self): self.assertRaises(kur.Hata, kur.denetle, {}, [disk()])

class Acilis(unittest.TestCase):
    def test_secenekler(self):
        for a in ("limine", "grub", "systemd"): self.assertEqual(kur.denetle({**IYI, "acilis": a}, [disk()])["acilis"], a)
        for a in ("", "lilo", None): self.assertRaises(kur.Hata, kur.denetle, {**IYI, "acilis": a}, [disk()])
    def test_systemd_boot_bios_ta_diske_dokunmadan_durur(self):
        cagrilar = []; eski = kur.calistir, kur.diski_hazirla, kur.temizle, kur.yaz, os.environ.get("FANUS_UEFI"), kur.DENEME
        try:
            kur.calistir = lambda *k, **a: cagrilar.append(k); kur.diski_hazirla = lambda *a: cagrilar.append("disk"); kur.temizle = lambda: None; kur.yaz = lambda *a, **k: None
            kur.DENEME = True; os.environ["FANUS_UEFI"] = "0"
            self.assertRaises(kur.Hata, kur.kur, kur.denetle({**IYI, "acilis": "systemd"}, [disk()])); self.assertEqual(cagrilar, [])
        finally:
            kur.calistir, kur.diski_hazirla, kur.temizle, kur.yaz, e, kur.DENEME = eski
            os.environ.pop("FANUS_UEFI", None)
            if e is not None: os.environ["FANUS_UEFI"] = e

class Masaustleri(unittest.TestCase):
    def test_listede_tanimli(self):
        t = open(os.path.join(os.path.dirname(yol), "../../share/fanus/masaustu/liste.sh")).read()
        for m in kur.MASAUSTU:
            if m != "hypr": self.assertIn(f"PAKET[{m}]=", t); self.assertIn(f"OTURUM[{m}]=", t)

class Dosyalar(unittest.TestCase):
    def test_bolum_yolu(self):
        for d, b in (("/dev/sda", "/dev/sda2"), ("/dev/nvme0n1", "/dev/nvme0n1p2"), ("/dev/mmcblk0", "/dev/mmcblk0p2"), ("/dev/loop0", "/dev/loop0p2")): self.assertEqual(kur.bolum(d, 2), b)
    def test_fstab(self):
        t = kur.fstab("KOK", "BOOT"); s = [l.split() for l in t.splitlines() if l and l[0] != "#"]
        self.assertEqual([x[1] for x in s], ["/", "/home", "/var/log", "/var/cache/pacman/pkg", "/boot"]); self.assertTrue(all(len(x) == 6 for x in s))
        self.assertIn("subvol=/@home", s[1][3]); self.assertEqual(s[4][2], "vfat")
    def test_cekirdek_satiri(self):
        self.assertEqual(kur.satir("KOK", None), "root=UUID=KOK rootflags=subvol=/@ rw quiet splash")
        self.assertEqual(kur.satir("KOK", "L"), "rd.luks.name=L=fanus root=/dev/mapper/fanus rootflags=subvol=/@ rw quiet splash")
    def test_klavye(self):
        self.assertIn('"XkbVariant" "f"', kur.xkb("tr:f")); self.assertIn('"XkbLayout" "us"', kur.xkb("us")); self.assertNotIn("XkbOptions", kur.xkb("tr"))
        self.assertEqual({k: kur.KLAVYE[k][2] for k in ("tr", "tr:f", "us", "de")}, {"tr": "trq", "tr:f": "trf", "us": "us", "de": "de"})
        self.assertEqual(kur.vconsole("tr:f"), "KEYMAP=trf\nXKBLAYOUT=tr\nXKBVARIANT=f\n")
    def test_latin_olmayan_klavye(self):
        self.assertEqual(kur.KLAVYE["ru:phonetic"][:3], ("us,ru", ",phonetic", "us")); self.assertIn("grp:alt_shift_toggle", kur.xkb("gr"))
        for k in ("tr", "tr:f", "fr", "de:neo", "cz", "jp", "pl", "vn"): self.assertNotIn(",", kur.KLAVYE[k][0], k)
        for k in ("ru", "ua", "gr", "il", "ara", "ir", "ge", "in", "th"): self.assertTrue(kur.KLAVYE[k][0].startswith("us,"), k)
        self.assertGreater(len(kur.KLAVYE), 500)
    def test_saat(self):
        self.assertEqual(kur.denetle({**IYI, "saat": "America/New_York"}, [disk()])["saat"], "America/New_York"); self.assertGreater(len(kur.SAAT), 400)
        for z in ("", "../../etc/passwd", "Europe/Yok", None): self.assertRaises(kur.Hata, kur.denetle, {**IYI, "saat": z}, [disk()])
        for z in kur.SAAT: self.assertRegex(z, r"^[A-Za-z0-9_+/-]+$")
    def test_acilis_menusu_kendiliginden_ilerler(self):
        t = open(os.path.join(os.path.dirname(yol), "../../share/fanus/limine.conf")).read().splitlines()
        self.assertIn("default_entry: 2", t); self.assertIn("timeout: 5", t)
    def test_yuzde_okuma(self): self.assertEqual([kur.yuzde_oku(s) for s in ("[====/   ]  50/200  25%", "7", "100", "xattr hata")], [25, 7, 100, None])
unittest.main()
