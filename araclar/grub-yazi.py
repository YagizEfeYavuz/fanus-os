#!/usr/bin/env python3
"""GRUB temasının yazı tipleri: grub-yazi.py <Rubik.ttf>   (fonttools ve grub-mkfont gerekir)
GRUB değişken yazı tipi bilmez; Rubik'in 500 kalınlığı ayrı dosyaya çıkarılıp iki boyda çevrilir."""
import os, subprocess, sys, tempfile
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
o = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "profil/ortak/airootfs/usr/share/fanus/grub"); os.makedirs(o, exist_ok=True)
with tempfile.TemporaryDirectory() as g:
    instantiateVariableFont(TTFont(sys.argv[1]), {"wght": 500}).save(g + "/r.ttf")
    for ad, boy in (("buyuk", 30), ("kucuk", 20)):
        subprocess.run(["grub-mkfont", "-s", str(boy), "-n", "Fanus " + ad.capitalize(), "-r", "0x20-0x17f,0x2010-0x2026", "-o", f"{o}/{ad}.pf2", g + "/r.ttf"], check=True)
