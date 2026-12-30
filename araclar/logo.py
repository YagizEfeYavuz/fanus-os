#!/usr/bin/env python3
"""Fish karşılamasındaki fanusu üretir: elle çizilmiş piksel resim -> yarım blok karakterler.
   logo.py > profil/ortak/skel/.config/fastfetch/fanus.txt
   Renkler @SU@ gibi adlarla yazılır; fish bunları duvar kâğıdının renkleriyle doldurur."""
RESIM = """
......CCCCCCCCCCCCCC......
......C............C......
.......CC........CC.......
.....CC............CC.....
....C................C....
...C.G................C...
..C.GG.................C..
..C.G..............b...C..
.C.G....................C.
.C................b.....C.
CwWWWwwwWWWwwwWWWwwwWWWwwC
CwwwwwwwwwwwwwwwwwwwwbwwwC
CwwwwwwwwwwwwwwwwwwwwwwwwC
CwwwwBBTBBwwwBwwwwwwwwwwwC
CwwBBBBTBBBwBBwwwwSwSSwwwC
CwwBkBBTBBBBBBwwwwwSSSkSwC
CwwBBBBTBBBBBBwwwwSwSSwwwC
CwwBPPPPPBBwBBwwwwwwwwwwwC
CdwwwPPPPwwwwBwwwwwwwwywdC
.CdddwwwwwddddwwyddddyydC.
.CddyddddddddddddyyddyddC.
..CdyyddddddddMddyddyydC..
..CKKyKKddKKMMMMMyKKyKKC..
...CKKKKKKKKKMMMKKKKKKC...
....CCKKKKKKKMKMKKKKCC....
......CCCCCCCCCCCCCC......
""".strip("\n").split("\n")
AD = {"C": "CAM", "G": "ISIK", "w": "SU", "W": "KOPUK", "b": "KOPUK", "B": "BALIK", "P": "KARIN", "k": "GOZ", "K": "KUM", "y": "YOSUN",
      "d": "DERIN", "T": "SERIT", "S": "SARI", "M": "YILDIZ"}
assert all(len(s) == 26 for s in RESIM), [len(s) for s in RESIM]
for ust, alt in zip(RESIM[::2], RESIM[1::2]):
    satir = ""
    for u, a in zip(ust, alt):
        u, a = AD.get(u), AD.get(a)
        if not u and not a: satir += "\x1b[0m "
        elif u and not a: satir += f"\x1b[0;38;2;@{u}@m▀"
        elif a and not u: satir += f"\x1b[0;38;2;@{a}@m▄"
        else: satir += f"\x1b[0;38;2;@{u}@;48;2;@{a}@m▀"
    print(satir + "\x1b[0m")
