#!/usr/bin/env python3
"""Fanus manzaraları: altı düz renkli çizim, 1600x900.   python3 araclar/manzara.py  ->  araclar/manzara/*.svg
Rastgelelik tohumludur, çıktı her seferinde aynıdır. Her resimde küçük turuncu bir balık saklıdır."""
import math, os, random
N = lambda v: f"{v:.1f}".rstrip("0").rstrip(".")
def yol(d, f, o=None, ek=""): return f'<path d="{d}" fill="{f}"{f" opacity=\"{o}\"" if o else ""}{ek}/>'
def ciz(d, r, k, o=None): return f'<path d="{d}" fill="none" stroke="{r}" stroke-width="{N(k)}" stroke-linecap="round" stroke-linejoin="round"{f" opacity=\"{o}\"" if o else ""}/>'
def cok(p, f, o=None): return yol("M" + "L".join(f"{N(x)} {N(y)}" for x, y in p) + "z", f, o)
def daire(x, y, r, f, o=None): return f'<circle cx="{N(x)}" cy="{N(y)}" r="{N(r)}" fill="{f}"{f" opacity=\"{o}\"" if o else ""}/>'
def elips(x, y, a, b, f, o=None): return f'<ellipse cx="{N(x)}" cy="{N(y)}" rx="{N(a)}" ry="{N(b)}" fill="{f}"{f" opacity=\"{o}\"" if o else ""}/>'
def kutu(x, y, w, h, f, r=0, o=None): return f'<rect x="{N(x)}" y="{N(y)}" width="{N(w)}" height="{N(h)}" fill="{f}"{f" rx=\"{N(r)}\"" if r else ""}{f" opacity=\"{o}\"" if o else ""}/>'
def hap(x, y, w, h, f, o=None): return kutu(x - w / 2, y - h / 2, w, h, f, h / 2, o)
def g(ic, t="", o=None): return f'<g{f" transform=\"{t}\"" if t else ""}{f" opacity=\"{o}\"" if o else ""}>{ic}</g>'
def yumusak(p, kapali=False):  # Catmull-Rom -> Bezier
    n = len(p); d = f"M{N(p[0][0])} {N(p[0][1])}"; A = lambda i: p[i % n] if kapali else p[max(0, min(n - 1, i))]
    for i in range(n if kapali else n - 1):
        a, b, c, e = A(i - 1), A(i), A(i + 1), A(i + 2)
        d += "C" + " ".join(N(v) for v in (b[0] + (c[0] - a[0]) / 6, b[1] + (c[1] - a[1]) / 6, c[0] - (e[0] - b[0]) / 6, c[1] - (e[1] - b[1]) / 6, *c))
    return d + ("z" if kapali else "")
def bant(r, y, gen, f, adim=160, o=None, alt=900):  # dalgalı üst kenar, dibe kadar dolu
    s = r.random() * 6; p = [(x, y + gen * math.sin(x / 250 + s) + gen * .45 * math.sin(x / 97 + 2 * s)) for x in range(-adim, 1601 + adim, adim)]
    return yol(yumusak(p) + f"L{1600 + adim} {alt}L{-adim} {alt}z", f, o)
def bulut(r, x, y, w, f, o=None, kat=2, h=22):  # yassı, uçları incelen şeritler; üstleri hafif kabarık
    c = ""; yn = r.choice((-1, 1))
    for i in range(kat):
        k = w * (1, .74, .5)[i % 3] * r.uniform(.94, 1.06); X = x + yn * (0, .24, -.2)[i % 3] * w; Y = y + (0, .78, -.62)[i % 3] * h; b = h * (1, .72, .62)[i % 3]; a = X - k / 2
        u = [(a, Y)] + [(a + k * s, Y - b * q * r.uniform(.85, 1.1)) for s, q in ((.14, .2), (.3, .62), (.44, .56), (.6, .86), (.76, .4), (.9, .12))] + [(a + k, Y)]
        c += yol(yumusak(u) + f"C{N(a + k * .86)} {N(Y + b * .3)} {N(a + k * .14)} {N(Y + b * .3)} {N(a)} {N(Y)}z", f)
    return g(c, o=o)
def pul(r, x, y0, y1, w0, w1, f, n, o=None):  # suda ışık yansıması
    c = ""
    for i in range(n):
        t = i / (n - 1); w = (w0 + (w1 - w0) * t) * r.uniform(.45, 1); c += hap(x + r.uniform(-.3, .3) * (w0 + (w1 - w0) * t), y0 + (y1 - y0) * t ** 1.25, w, 4 + 4 * t, f)
    return g(c, o=o)
def balik(x, y, b, f="#ff8f70", goz="#1f1b24", yon=1, yuzgec=None, aci=0):
    c = yol("M-52 0C-34-26 6-30 34-3L62-24C58-8 58 8 62 24L34 3C6 30-34 26-52 0z", f) + (yol("M-8-21C2-38 20-36 26-26L18-14z", yuzgec) + yol("M-6 8C4 12 10 22 2 28-6 24-10 16-6 8z", yuzgec) + ciz("M-27-13Q-19 0-27 13", yuzgec, 3) if yuzgec else "") + daire(-35, -5, 4, goz)
    return g(c, f"translate({N(x)} {N(y)}) rotate({N(aci)}) scale({N(b * yon) if abs(b) > .3 else round(b * yon, 2)} {N(b) if abs(b) > .3 else round(b, 2)})")
def surü(r, x, y, n, ya, yb, b, f, yon=1, o=None):
    c = ""
    for _ in range(n):
        a = r.random() * 6.28; q = math.sqrt(r.random()); k = b * r.uniform(.75, 1.2)
        c += g(yol("M-9 0C-5-5 3-5 7-1L12-5V5L7 1C3 5-5 5-9 0z", f), f"translate({N(x + math.cos(a) * q * ya)} {N(y + math.sin(a) * q * yb)}) scale({round(k * yon, 2)} {round(k, 2)}) rotate({N(r.uniform(-8, 8))})")
    return g(c, o=o)
def marti(x, y, b, f): return ciz(f"M{N(x - 15 * b)} {N(y - 5 * b)}Q{N(x - 6 * b)} {N(y - 9 * b)} {N(x)} {N(y)}Q{N(x + 6 * b)} {N(y - 9 * b)} {N(x + 15 * b)} {N(y - 5 * b)}", f, 2.6 * b)
def ot(r, x, y, n, h, f, yay=30):
    return "".join(yol(f"M{N(a)} {N(y)}Q{N(a + e * .3)} {N(y - k * .6)} {N(a + e)} {N(y - k)}Q{N(a + e * .3 + 5)} {N(y - k * .5)} {N(a + 6)} {N(y)}z", f) for a, e, k in ((x + r.uniform(-yay, yay), r.uniform(-16, 16), h * r.uniform(.5, 1)) for _ in range(n)))

# ---------------------------------------------------------------- Fener: gün batımı
def fener():
    r = random.Random(4); c = kutu(0, 0, 1600, 900, "#53303d")
    for y, f in ((52, "#6a3740"), (128, "#84423f"), (212, "#a85643"), (292, "#cf7747"), (364, "#e8965a"), (424, "#f6bf7c")): c += bant(r, y, 9, f)
    for _ in range(26): c += daire(r.uniform(0, 1600), r.uniform(8, 150), r.uniform(1, 2.4), "#ffe2a6", round(r.uniform(.35, .9), 2))
    c += daire(560, 470, 178, "#ffe2a6", .13) + daire(560, 470, 134, "#ffe2a6", .2) + daire(560, 470, 92, "#ffe2a6")
    c += bulut(r, 250, 196, 330, "#c4694a", .8) + bulut(r, 900, 150, 270, "#9a4e44", .9) + bulut(r, 760, 322, 250, "#f3b06f", .85, 3) + bulut(r, 116, 356, 240, "#f3b06f", .75, 3) + bulut(r, 1470, 262, 300, "#d98352", .75) + bulut(r, 482, 420, 210, "#fbd294", .9, 2, 15)
    # uzak kıyı
    c += yol(yumusak([(-20, 512), (90, 470), (170, 488), (262, 446), (352, 492), (470, 520), (640, 536)]) + "L640 545L-20 545z", "#c97a55") + yol(yumusak([(-20, 522), (60, 500), (150, 516), (240, 494), (330, 526), (420, 540)]) + "L420 545L-20 545z", "#94504a")
    c += yol(yumusak([(860, 540), (980, 512), (1080, 524), (1200, 490), (1340, 510), (1480, 470), (1620, 498)]) + "L1620 545L860 545z", "#b2664e")
    c += kutu(0, 538, 1600, 362, "#3a8597")
    for y, f in ((566, "#2f7b8e"), (606, "#2a6d82"), (662, "#235f74"), (734, "#1d5266"), (820, "#184558")): c += bant(r, y, 5, f, 80)
    c += pul(r, 560, 550, 770, 210, 330, "#ffe2a6", 15, .92) + pul(r, 330, 560, 700, 40, 120, "#5da5b0", 7, .8) + pul(r, 880, 565, 760, 60, 200, "#5da5b0", 9, .65) + pul(r, 140, 700, 860, 100, 260, "#3f8a9b", 7, .7)
    for x, y, b in ((760, 545, .34), (842, 549, .24)): c += g(cok([(0, 0), (0, -58), (-36, 0)], "#7d4a49") + cok([(6, 0), (6, -72), (44, 0)], "#7d4a49") + cok([(-42, 6), (50, 6), (34, 24), (-26, 24)], "#53303d"), f"translate({x} {y}) scale({b})")
    # yelkenli
    t = yol("M-8-8V-128C-46-92-66-50-72-8z", "#f5e3cd") + yol("M8-8V-150C40-104 62-54 66-8z", "#fff3df") + yol("M8-8V-150C18-104 22-54 20-8z", "#e6c9ab") + ciz("M0 8V-162", "#2c2937", 5) + yol("M3-162l28 9-28 9z", "#c9444a") + yol("M-92 4H92L64 44C20 52-30 52-64 44z", "#2c2937") + yol("M-92 4H92L86 13H-86z", "#c9444a") + ciz("M-46 26H40", "#4a4557", 4) + daire(-14, -6, 9, "#ffc4a4") + yol("M-28 6C-26-8-4-8-2 6z", "#3d8f9b")
    c += g(t, "translate(296 640)") + g(yol("M-64 50H64L30 66C20 60 10 72 0 62-14 74-24 60-40 66z", "#17394a") + yol("M-46 74H40L20 84C8 78-8 88-30 82z", "#17394a", .7), "translate(296 640)") + hap(296, 692, 236, 6, "#6fb3bb", .8)
    for x, y, w in ((968, 868, 150), (1006, 806, 110), (1050, 772, 90), (930, 838, 70), (900, 888, 120)): c += hap(x, y, w, 7, "#cfe3e0", .85)
    # kayalık
    c += cok([(960, 900), (1012, 792), (1046, 764), (1068, 704), (1146, 672), (1190, 604), (1236, 586), (1382, 588), (1432, 628), (1500, 652), (1620, 664), (1620, 900)], "#2c2937")
    for p, f in (([(1068, 704), (1146, 672), (1128, 748), (1088, 800), (1046, 764)], "#474255"), ([(1146, 672), (1190, 604), (1236, 586), (1222, 676), (1128, 748)], "#544d63"), ([(1012, 792), (1046, 764), (1088, 800), (1060, 900), (960, 900)], "#3a3646"), ([(1222, 676), (1236, 586), (1382, 588), (1340, 660), (1290, 700)], "#403b4e"), ([(1290, 700), (1340, 660), (1432, 628), (1500, 652), (1420, 742), (1330, 780)], "#353142"), ([(1128, 748), (1222, 676), (1290, 700), (1250, 806), (1150, 840), (1088, 800)], "#383445"), ([(1420, 742), (1500, 652), (1620, 664), (1620, 760), (1510, 800)], "#3d384a"), ([(1250, 806), (1330, 780), (1420, 742), (1510, 800), (1460, 900), (1240, 900)], "#262330")): c += cok(p, f)
    c += yol(yumusak([(1190, 604), (1236, 583), (1300, 578), (1382, 584), (1432, 624), (1500, 648), (1620, 658)]) + "L1620 676L1500 664L1426 640L1378 600L1236 598z", "#5e6b4e") + ot(r, 1216, 596, 9, 22, "#73825a", 24) + ot(r, 1410, 622, 9, 24, "#73825a", 26) + ot(r, 1540, 662, 14, 22, "#73825a", 60)
    # bekçinin evi
    c += kutu(1424, 566, 112, 74, "#e9d6c0") + kutu(1500, 566, 36, 74, "#c9ab97") + cok([(1410, 570), (1440, 520), (1520, 520), (1550, 570)], "#8f3b44") + cok([(1520, 520), (1550, 570), (1500, 570)], "#74303d") + kutu(1448, 500, 18, 32, "#74303d") + kutu(1440, 586, 22, 24, "#ffd98c") + ciz("M1451 586v24M1440 598h22", "#74303d", 3) + kutu(1474, 590, 20, 50, "#53303d", 3) + ciz(yumusak([(1457, 492), (1450, 468), (1466, 446), (1458, 420)]), "#e8b48f", 9, .55)
    # fener kulesi
    kule = lambda y: 27 + (y - 300) * .096
    c += cok([(1310 - kule(300), 300), (1310 + kule(300), 300), (1310 + kule(596), 596), (1310 - kule(596), 596)], "#f8ecdd")
    for a, b in ((342, 392), (442, 492), (542, 596)): c += cok([(1310 - kule(a), a), (1310 + kule(a), a), (1310 + kule(b), b), (1310 - kule(b), b)], "#c9444a")
    c += cok([(1322, 300), (1310 + kule(300), 300), (1310 + kule(596), 596), (1330, 596)], "#3b2438", .2) + "".join(kutu(1296, y, 14, 22, "#53303d", 7) for y in (356, 456)) + yol("M1294 596v-26a13 13 0 0 1 26 0v26z", "#53303d")
    c += kutu(1262, 288, 96, 13, "#2c2937", 3) + ciz("M1266 288v-17H1354v17M1284 271v17M1302 271v17M1320 271v17M1338 271v17", "#2c2937", 3.4) + kutu(1284, 232, 52, 56, "#fff0c4") + ciz("M1284 232v56M1301 232v56M1319 232v56M1336 232v56", "#2c2937", 4) + daire(1310, 258, 13, "#ffffff") + yol("M1276 234C1280 204 1298 194 1310 190C1322 194 1340 204 1344 234z", "#c9444a") + yol("M1310 190C1322 194 1340 204 1344 234H1322z", "#9d3343") + ciz("M1310 190v-20", "#2c2937", 5) + daire(1310, 168, 5, "#2c2937")
    c = '<defs><linearGradient id="h" x1="1" x2="0"><stop offset="0" stop-color="#fff0c4" stop-opacity=".62"/><stop offset="1" stop-color="#fff0c4" stop-opacity=".08"/></linearGradient></defs>' + c + cok([(1284, 252), (-40, 40), (-40, 300), (1284, 266)], "url(#h)") + cok([(1336, 252), (1640, 196), (1640, 300), (1336, 266)], "#fff0c4", .22)
    c += marti(1080, 330, 1.2, "#53303d") + marti(1130, 296, .9, "#53303d") + marti(1024, 300, .8, "#53303d") + marti(700, 250, .8, "#6a3740")
    return c + balik(742, 742, .36, aci=-28) + ciz("M716 762q10-8 22 0M750 766q10-8 22 0", "#cfe3e0", 4)

# ---------------------------------------------------------------- Mercan: sığ resif
def dallan(r, x, y, a, u, k, d, f, yay=.5):
    x2, y2 = x + math.cos(a) * u, y + math.sin(a) * u; b = a + r.uniform(-.2, .2)
    c = ciz(f"M{N(x)} {N(y)}Q{N(x + math.cos(b) * u * .5)} {N(y + math.sin(b) * u * .5)} {N(x2)} {N(y2)}", f, k)
    if d: c += "".join(dallan(r, x2, y2, a + s * r.uniform(.6, 1.2) * yay, u * r.uniform(.66, .86), k * .74, d - 1, f, yay) for s in ((-1, 1) if r.random() < .72 or d > 2 else (r.choice((-1, 1)),)))
    return c
def tup(x, y, w, h, f, ic, e=0): return yol(f"M{N(x - w / 2)} {N(y)}Q{N(x - w / 2 + e * .3)} {N(y - h / 2)} {N(x - w * .56 + e)} {N(y - h)}H{N(x + w * .56 + e)}Q{N(x + w / 2 + e * .3)} {N(y - h / 2)} {N(x + w / 2)} {N(y)}z", f) + elips(x + e, y - h, w * .56, w * .2, ic)
def yelpaze(r, x, y, b, f, n=15):
    c = ""
    for i in range(n):
        a = -math.pi / 2 + (i - (n - 1) / 2) * .15; u = b * (1 - .3 * abs(i - (n - 1) / 2) / n * 2) * r.uniform(.9, 1.05); c += dallan(r, x, y, a, u * .52, 7, 2, f, .3)
    return c + ciz(f"M{x} {y + 30}V{y - 10}", f, 15)
def beyin(r, x, y, a, b, f, k):
    c = yol(f"M{x - a} {y}C{x - a} {y - b * 1.3} {x + a} {y - b * 1.3} {x + a} {y}z", f)
    for i in range(5):
        q = .84 - i * .17; p = [(x + math.cos(t) * a * q * (1 + .07 * math.sin(t * 9 + i)), y - math.sin(t) * b * .97 * q * (1 + .07 * math.cos(t * 11 + i))) for t in [math.pi * j / 16 for j in range(1, 16)]]
        c += ciz(yumusak(p), k, 5)
    return c
def zanklus(x, y, b, acik, koyu, sari, no, aci=0):  # sola bakar
    gv = "M-78 14C-70 4-60-2-54-10C-48-34-30-52-6-58C6-62 14-70 24-82C48-112 84-134 132-144C96-118 74-88 62-52C58-38 58-22 64-6L64 8C56 16 54 28 50 42C44 64 30 84 8 98C6 78-4 62-20 52C-40 40-52 30-58 22C-64 21-72 20-78 18z"
    ic = yol(gv, acik) + yol("M-2-90C18-50 24 44 4 110L64 110V-90z", sari) + yol("M-58-80C-30-46-22 28-44 80L-12 96C8 40 6-34-22-84z", koyu) + yol("M30-100C46-50 48 30 24 104L52 96C70 34 68-30 56-90z", koyu) + yol("M-80 8L-60-2-58 24-80 24z", koyu)
    return g(f'<clipPath id="{no}"><path d="{gv}"/></clipPath><g clip-path="url(#{no})">{ic}</g>' + yol("M62-6C74-12 84-18 92-28C88-10 88 14 92 32C84 20 74 14 62 8z", koyu) + daire(-38, -10, 5.4, acik) + daire(-38, -10, 3, "#1f1b24") + ciz("M-8 12C2 8 14 10 20 18", koyu, 4), f"translate({x} {y}) rotate({aci}) scale({b})")
def mercan():
    r = random.Random(11); c = kutu(0, 0, 1600, 900, "#f7bfa0")
    for y, f in ((92, "#f2a88f"), (196, "#eb9483"), (312, "#e37c79"), (430, "#d8646f"), (560, "#c35265")): c += bant(r, y, 20, f, 200)
    for x, w, k, o in ((120, 90, 330, .16), (330, 50, 300, .13), (560, 130, 270, .15), (860, 60, 240, .12), (1080, 100, 210, .13)): c += cok([(x, -10), (x + w, -10), (x + w * 2.1 + k, 760), (x + k, 760)], "#fff1df", o)
    s = random.Random(2); u = "".join(dallan(s, x, 720, -1.57 + s.uniform(-.2, .2), s.uniform(60, 92), 17, 3, "#c65a69") for x in (90, 260, 520, 742, 960, 1150, 1390, 1540))
    c += g(u, o=.75) + yol(yumusak([(-20, 700), (180, 640), (380, 690), (600, 652), (840, 704), (1060, 650), (1300, 694), (1620, 640)]) + "L1620 900L-20 900z", "#aa4460")
    c += surü(r, 420, 262, 34, 190, 62, 1.25, "#fbe0c8", -1, .9) + surü(r, 1290, 190, 16, 100, 34, .85, "#fbd0b6", 1, .8)
    m = random.Random(8); c += dallan(m, 1010, 730, -1.7, 84, 22, 4, "#8a3357") + dallan(m, 640, 736, -1.45, 72, 19, 4, "#f0a184") + yelpaze(m, 860, 720, 170, "#d86d76") + beyin(m, 432, 778, 100, 112, "#d0727a", "#a9485f")
    c += yol(yumusak([(-20, 790), (160, 742), (400, 776), (660, 734), (900, 782), (1180, 736), (1400, 772), (1620, 730)]) + "L1620 900L-20 900z", "#8a3357")
    c += "".join(tup(x, y + 40, w, h + 40, f, "#5c2145", e) for x, y, w, h, f, e in ((1268, 802, 46, 176, "#e8936f", -20), (1318, 806, 54, 236, "#f2ad82", 6), (1372, 806, 44, 150, "#d97a66", 26), (1230, 806, 36, 104, "#d97a66", -34)))
    c += dallan(m, 196, 830, -1.52, 118, 34, 4, "#6d2549") + dallan(m, 1486, 836, -1.68, 124, 32, 4, "#ffc7a0")
    c += beyin(m, 1120, 838, 112, 104, "#b04a66", "#7c2a4f") + yelpaze(m, 372, 822, 188, "#f0a184", 13)
    c += yol(yumusak([(-20, 846), (220, 812), (520, 838), (800, 808), (1080, 842), (1340, 814), (1620, 840)]) + "L1620 900L-20 900z", "#5c2145")
    # şakayık ve palyaço balığı
    for i in range(30):
        a = -math.pi / 2 + (i - 14.5) * .088; u = m.uniform(78, 116); x = 706 + (i - 14.5) * 4.6; e = m.uniform(-18, 18); X, Y = x + math.cos(a) * u, 838 + math.sin(a) * u; c += ciz(f"M{N(x)} 842Q{N(x + math.cos(a) * u * .5 + e)} {N(838 + math.sin(a) * u * .6)} {N(X)} {N(Y)}", ("#f6cdb8", "#efb3a4", "#fbdfcb")[i % 3], 11) + daire(X, Y, 7, "#e0697c")
    c += elips(706, 846, 84, 22, "#7c2a4f")
    c += g(yol("M-52 0C-34-26 6-30 34-3L62-24C58-8 58 8 62 24L34 3C6 30-34 26-52 0z", "#ff8f70") + yol("M-24-21C-14-10-14 10-24 21L-13 24C-5 10-5-10-13-24z", "#fff3e4") + yol("M12-19C18-8 18 8 12 19L21 12C26 5 26-5 21-12z", "#fff3e4") + daire(-37, -5, 4.4, "#1f1b24"), "translate(794 716) rotate(-12) scale(.92)")
    # zanklus çifti: ince uzun sırt yüzgeci, koyu bantlar; uzaktaki suyun rengine karışır
    c += zanklus(1196, 336, .62, "#f3b49b", "#c9606c", "#eb9a86", "n2", 6) + zanklus(1010, 392, 1, "#ffe6cd", "#5c2145", "#f5b27c", "n1", -4)
    for x, y, b in ((604, 560, 13), (632, 516, 8), (612, 480, 5), (896, 372, 7), (880, 346, 5), (890, 322, 3), (246, 420, 10), (268, 384, 6)): c += f'<circle cx="{x}" cy="{y}" r="{b}" fill="none" stroke="#fff0dd" stroke-width="3" opacity=".85"/>'
    for x, y, b, f in ((560, 868, 26, "#ffc7a0"), (1010, 874, 20, "#e37c79")): c += g(cok([(math.cos(-1.57 + i * .6283) * (1 if i % 2 == 0 else .45) * b, math.sin(-1.57 + i * .6283) * (1 if i % 2 == 0 else .45) * b) for i in range(10)], f), f"translate({x} {y}) rotate(14)")
    return c + ot(r, 60, 906, 16, 120, "#4a1839", 80) + ot(r, 1560, 906, 14, 110, "#4a1839", 70)

# ---------------------------------------------------------------- Derin deniz: balina ve yavrusu
def yosun(r, x, y, h, f, y2):
    p = [(x + math.sin(i * .9 + x) * 16, y - h * i / 9) for i in range(10)]; c = ciz(yumusak(p), f, 7)
    for i in range(1, 10):
        for s in (-1, 1):
            a, b = p[i]; u = 46 * (1 - i / 14) * r.uniform(.8, 1.15); c += yol(f"M{N(a)} {N(b + 10)}Q{N(a + s * u * .5)} {N(b - 4)} {N(a + s * u)} {N(b - 26)}Q{N(a + s * u * .35)} {N(b - 24)} {N(a)} {N(b - 4)}z", f if s < 0 else y2)
    return c
def deniz_anasi(x, y, b, f, k):
    c = "".join(ciz(yumusak([(-26 + i * 13, 8), (-32 + i * 14, 40), (-20 + i * 11, 74), (-30 + i * 14, 108 - abs(2 - i) * 14)]), k, 4) for i in range(5))
    return g(c + yol("M-46 10C-46-54 46-54 46 10C36 2 28 16 18 8 10 18-6 18-14 8-24 16-34 2-46 10z", f) + yol("M-30-6C-28-30-10-34-2-34-16-26-22-14-22-4z", "#fff", .4), f"translate({x} {y}) scale({b})", .85)
def balina(no="w"):  # kambur balina, sola bakar; 0,0 gövdenin ortası
    gv = "M-410 24C-392 2-340-20-250-44C-150-72-50-94 60-92C110-91 150-86 176-78C190-98 214-104 236-98C228-84 232-70 246-58C300-42 350-24 402-8C436-22 466-54 488-108C508-86 514-60 508-36C534-38 562-30 590-10C552 16 500 28 452 22C430 26 408 26 388 24C320 34 250 52 170 76C90 100-20 116-130 110C-240 104-340 78-392 50C-404 42-410 34-410 24z"
    ic = yol(gv, "#1d5260") + yol("M-430-20C-300-44-190-40-80-40C60-40 200-20 330 0C420 14 500-10 600-20V-140H-430z", "#286673")
    ic += yol("M-420 30C-330 34-250 44-196 66C-120 78-40 74 40 56C20 90-10 130-60 140L-420 120z", "#a9cdc8") + "".join(ciz(f"M{-396 + i * 26} {38 + i * 11}C{-320 + i * 22} {52 + i * 10} {-200 + i * 14} {82 + i * 6} {-40 - i * 10} {76 + i * 7}", "#7fb0ae", 2.6) for i in range(6))
    ic += yol("M388 30C440 24 470 0 508-36C500 0 470 22 440 30z", "#17424f")
    c = f'<clipPath id="{no}"><path d="{gv}"/></clipPath><g clip-path="url(#{no})">{ic}</g>'
    c += ciz("M-408 27C-340 30-262 42-206 62C-199 64.5-193 68-189 73", "#123845", 4) + elips(-192, 44, 7, 5.4, "#0d2b35") + daire(-194, 42.4, 1.7, "#d8efe9") + ciz("M-206 40Q-194 33-180 40", "#163f4c", 2.6)
    # uzun göğüs yüzgeci, ön kenarı dalgalı
    c += yol("M-126 62C-122 96-112 122-92 146C-88 160-72 168-62 184C-46 196-34 212-14 222C14 238 44 244 66 238C44 214 18 182-4 150C-24 118-44 88-62 58z", "#153e4a") + yol("M-62 58C-44 88-24 118-4 150C18 182 44 214 66 238C38 224 4 196-20 164C-44 132-70 96-84 60z", "#2a6a77")
    return c + "".join(daire(x, y, q, "#5f9aa0", .7) for x, y, q in ((-372, 2, 3.4), (-346, -7, 2.8), (-352, 9, 2.4), (-316, -16, 3.2), (-318, 1, 2.4), (-284, -24, 2.8), (-290, -6, 2.2)))
def derin():
    r = random.Random(21); c = kutu(0, 0, 1600, 900, "#a6e3d1")
    for y, f in ((64, "#86d2c3"), (160, "#62bdb1"), (276, "#46a7a1"), (404, "#338f90"), (540, "#287a80"), (676, "#1f656f")): c += bant(r, y, 18, f, 200)
    for x, w, k, o in ((240, 70, 210, .2), (400, 130, 170, .17), (640, 60, 120, .16), (860, 150, 70, .15), (1160, 80, 10, .14), (1330, 60, -40, .12)): c += cok([(x, -10), (x + w, -10), (x + w * 2.35 + k, 860), (x + k * 1.1, 860)], "#eafff6", o)
    c += surü(r, 1220, 214, 46, 210, 70, 1.15, "#d8f5ea", -1, .75) + surü(r, 220, 300, 24, 130, 44, .9, "#d8f5ea", 1, .6)
    c += yol(yumusak([(-20, 790), (140, 720), (300, 760), (470, 716), (700, 780), (930, 736), (1180, 786), (1400, 726), (1620, 770)]) + "L1620 900L-20 900z", "#1a5560")
    c += g(balina(), "translate(720 452) rotate(-5) scale(1.12)") + g(balina("w2"), "translate(1150 672) rotate(-8) scale(.36)")
    c += deniz_anasi(1430, 380, 1, "#f2c9d8", "#e3a9c0") + deniz_anasi(1518, 250, .62, "#e8d6f0", "#cbb0dd") + deniz_anasi(110, 520, .74, "#f2c9d8", "#e3a9c0")
    for x, y, q in ((250, 330, 12), (276, 296, 8), (258, 262, 5), (232, 288, 6), (1360, 560, 8), (1378, 534, 5)): c += f'<circle cx="{x}" cy="{y}" r="{q}" fill="none" stroke="#eafff6" stroke-width="3" opacity=".9"/>'
    # batık çapa ve taban
    c += g(ciz("M0-70V66M-30-44H30M-58 20C-52 58-22 68 0 68S52 58 58 20", "#0f3440", 13) + '<circle cx="0" cy="-84" r="14" fill="none" stroke="#0f3440" stroke-width="9"/>', "translate(1006 852) rotate(13) scale(1.05)")
    c += yol(yumusak([(-20, 850), (180, 806), (420, 846), (660, 812), (900, 852), (1160, 816), (1400, 850), (1620, 812)]) + "L1620 900L-20 900z", "#123f4b")
    for x, h, k in ((40, 420, 0), (112, 320, 1), (186, 230, 0), (1452, 270, 1), (1524, 400, 0), (1588, 330, 1)): c += yosun(r, x, 880, h, "#0f3f49" if k else "#134b52", "#195c5f" if k else "#1f6b68")
    c += elips(330, 884, 90, 34, "#0d333d") + elips(420, 892, 60, 26, "#0f3a45") + elips(1300, 890, 110, 32, "#0d333d") + ot(r, 620, 900, 14, 60, "#195c5f", 70) + ot(r, 1160, 902, 10, 48, "#195c5f", 50)
    return c + balik(1330, 832, .34, yuzgec="#d9664f")

# ---------------------------------------------------------------- Gece limanı
def pencere_i(r, x, y, w, h, yanik): return kutu(x, y, w, h, yanik) + ciz(f"M{N(x + w / 2)} {N(y)}v{N(h)}M{N(x)} {N(y + h / 2)}h{N(w)}", "#141a33", 2)
def evler(r, y, f, yan, h0, h1, sik, cam=1):
    x, c, isik = -30, "", []
    while x < 1620:
        w = r.randint(74, 132); h = r.randint(h0, h1); tip = r.choice(("besik", "besik", "duz", "basamak", "kirma")); u = y - h
        c += kutu(x, u, w, h + 4, f) + kutu(x + w - 16, u, 16, h + 4, yan)
        if tip == "besik": c += cok([(x - 7, u + 1), (x + w / 2, u - w * .46), (x + w + 7, u + 1)], f) + cok([(x + w / 2, u - w * .46), (x + w + 7, u + 1), (x + w - 16, u + 1)], yan)
        elif tip == "kirma": c += cok([(x - 7, u + 1), (x + 20, u - 34), (x + w - 20, u - 34), (x + w + 7, u + 1)], yan)
        elif tip == "basamak": c += kutu(x + 14, u - 16, w - 28, 18, f) + kutu(x + 30, u - 32, w - 60, 18, f)
        else: c += kutu(x - 5, u - 8, w + 10, 10, yan)
        if r.random() < .6: c += kutu(x + w * .68, u - r.randint(30, 46), 13, 46, yan)
        if cam:
            for wy in range(int(u + 16), int(y - 34), 40):
                for wx in range(int(x + 13), int(x + w - 32), 30):
                    if r.random() < sik: q = r.choice(("#ffd27a", "#f6bd5c", "#ffe2a6", "#ffb468")); c += pencere_i(r, wx, wy, 15, 21, q); isik.append((wx + 7, q))
                    else: c += kutu(wx, wy, 15, 21, yan)
        x += w + r.choice((0, 0, 6, 14))
    return c, isik
def gece():
    r = random.Random(33); c = kutu(0, 0, 1600, 900, "#171d3b")
    for y, f in ((92, "#1b2346"), (196, "#212b54"), (306, "#293664"), (404, "#344579")): c += bant(r, y, 12, f, 200)
    for _ in range(95):
        q = r.uniform(.8, 2.4); c += daire(r.uniform(0, 1600), r.uniform(6, 330), q, r.choice(("#fff3d6", "#ffe2a6", "#cfd9ff")), round(r.uniform(.4, 1), 2))
    c += daire(372, 206, 150, "#f7e5b4", .07) + daire(372, 206, 114, "#f7e5b4", .1) + daire(372, 206, 80, "#f7e5b4") + daire(346, 186, 15, "#e3cd90") + daire(400, 232, 21, "#e3cd90") + daire(392, 172, 9, "#e3cd90") + daire(342, 236, 8, "#e3cd90")
    c += bulut(r, 520, 244, 270, "#3b4c84", .92, 2) + bulut(r, 1120, 196, 300, "#2f3d70", .95, 3) + bulut(r, 180, 330, 230, "#3f518c", .85, 2)
    c += yol(yumusak([(-20, 470), (160, 420), (330, 452), (520, 404), (740, 446), (960, 396), (1200, 440), (1420, 392), (1620, 430)]) + "L1620 600L-20 600z", "#263260")
    # uzaktaki fener
    c += cok([(1420, 352), (1700, 296), (1700, 376), (1420, 360)], "#ffe2a6", .2) + cok([(1404, 400), (1409, 362), (1423, 362), (1428, 400)], "#4a5c97") + kutu(1410, 350, 12, 12, "#ffe2a6") + cok([(1407, 351), (1416, 340), (1425, 351)], "#4a5c97")
    a, _ = evler(r, 590, "#202a55", "#1a2247", 60, 150, .16); b, isik = evler(r, 610, "#161c3a", "#10152d", 50, 116, .5); c += a + b
    # saat kulesi
    c += kutu(726, 386, 62, 224, "#161c3a") + kutu(772, 386, 16, 224, "#10152d") + cok([(714, 388), (757, 306), (800, 388)], "#10152d") + daire(757, 424, 21, "#ffe2a6") + ciz("M757 424v-13M757 424l10 5", "#161c3a", 3.4) + ciz("M757 306v-22", "#10152d", 4) + pencere_i(r, 749, 474, 16, 26, "#ffd27a") + pencere_i(r, 749, 526, 16, 26, "#ffb468")
    # rıhtım ve su
    c += kutu(0, 606, 1600, 26, "#2b2f4e") + "".join(kutu(x, 606, 3, 26, "#1f2340") for x in range(20, 1600, 46)) + kutu(0, 600, 1600, 8, "#3c4168")
    c += kutu(0, 632, 1600, 268, "#243161")
    for y, f in ((654, "#212c5a"), (704, "#1d2750"), (768, "#192145"), (838, "#151b3a")): c += bant(r, y, 5, f, 80)
    c += "".join(hap(x + r.uniform(-4, 4), y, r.uniform(8, 26), 5, q, round(.75 - (y - 640) / 330, 2)) for x, q in isik for y in range(642, 642 + r.randint(20, 118), 15)) + pul(r, 372, 650, 870, 110, 210, "#f7e5b4", 14, .55)
    for x in (120, 420, 980, 1290, 1530): c += daire(x, 536, 46, "#ffd27a", .1) + daire(x, 536, 26, "#ffd27a", .18) + ciz(f"M{x} 602V548", "#0d1126", 5) + kutu(x - 9, 524, 18, 24, "#ffe2a6", 4) + cok([(x - 13, 526), (x, 512), (x + 13, 526)], "#0d1126") + kutu(x - 10, 598, 20, 6, "#0d1126")
    # iskele
    c += kutu(1180, 700, 440, 15, "#4b3f52") + kutu(1180, 700, 440, 5, "#6a5868") + "".join(kutu(x, 690, 13, 96, "#33293f") + hap(x + 6, 790, 34, 5, "#3d4d86", .9) for x in (1196, 1290, 1384, 1478, 1572)) + kutu(1330, 672, 34, 28, "#6a5868") + kutu(1366, 678, 26, 22, "#4b3f52") + ciz("M1330 686h34", "#4b3f52", 3)
    # büyük yelkenli ve ışık dizisi
    t = yol("M-16-226C-58-146-104-64-146-14L-18-30z", "#d9d2c6") + yol("M-16-226C-40-150-62-80-78-22L-18-30z", "#eee7d8") + yol("M-4-34V-250C48-186 104-104 122-34z", "#f7f0e2") + yol("M-4-34V-250C14-190 26-104 28-34z", "#e2d9cb") + "".join(ciz(f"M-4 {y}L{x} {y + 5}", "#d3c9bb", 2) for x, y in ((38, -196), (74, -142), (104, -88)))
    t += ciz("M-10 0V-262", "#0d1126", 6) + ciz("M-10-28H128", "#0d1126", 5) + yol("M-8-262c12-6 20 4 34-2v18c-14 6-22-4-34 2z", "#e0525a")
    t += yol("M-156-10C-90 4 70 6 138-6L122 52C62 66-54 68-98 56C-126 40-146 16-156-10z", "#e9e2d3") + yol("M-156-10C-90 4 70 6 138-6L134 10C70 20-86 20-146 6z", "#d9484f") + yol("M-124 38C-60 52 60 50 127 34L122 52C62 66-54 68-98 56z", "#b9b1ad") + kutu(10, -20, 66, 18, "#cfc7bd", 4) + "".join(kutu(x, -15, 12, 8, "#ffd27a", 2) for x in (20, 38, 56))
    ip = yumusak([(-154, -10), (-96, -112), (-10, -262)]), yumusak([(136, -6), (86, -128), (-10, -262)]); t += ciz(ip[0], "#0d1126", 2) + ciz(ip[1], "#0d1126", 2)
    t += "".join(daire(x, y, 9, "#ffd27a", .18) + daire(x, y, 4, "#ffe2a6") for x, y in ((-142, -34), (-122, -70), (-98, -110), (-72, -154), (-44, -204), (128, -30), (110, -74), (87, -126), (56, -178), (22, -226)))
    c += g(t, "translate(1010 762)") + g(yol("M-96 68H98L70 84C50 78 30 92 0 82-30 94-50 78-72 86z", "#0f1430", .8), "translate(1010 762)") + hap(1010, 834, 320, 6, "#3d4d86", .9) + pul(r, 1010, 844, 886, 180, 240, "#e9e2d3", 4, .35)
    c += g(yol("M-70 0H62L78-14H92L74 34H-52z", "#8a3f4c") + yol("M-70 0H62L78-14H92L87 0 84 9H-66z", "#c86a5e") + kutu(-26, -36, 46, 36, "#e9e2d3", 3) + kutu(-16, -28, 14, 14, "#ffd27a") + kutu(4, -28, 10, 14, "#2c3a6b") + kutu(-32, -42, 58, 8, "#8a3f4c", 3) + ciz("M36 0V-66M36-60L74-14", "#0d1126", 4) + daire(36, -68, 5, "#ff8f70"), "translate(190 716)") + hap(190, 754, 180, 5, "#3d4d86", .9)
    return c + balik(560, 846, .34, aci=-16) + ciz("M536 860q10-8 22 0M572 862q10-8 22 0", "#5a6db0", 4)

# ---------------------------------------------------------------- Buzul: kuzey ışıkları
def perde(r, y, h, kim, w=10):  # y(x): alt kenar, h(x): boy
    c, o = "", .8
    for x in range(-10, 1610, w):
        o = max(.45, min(1, o + r.uniform(-.13, .13))); a, u = y(x), h(x) * r.uniform(.94, 1.04); c += cok([(x, a), (x + w + .6, y(x + w)), (x + w + .6 - u * .06, y(x + w) - u), (x - u * .06, a - u)], f"url(#{kim})", round(o, 2))
    return c
def penguen(x, y, b, yon=1): return g(yol("M-17 0C-24-34-16-66 0-66S24-34 17 0z", "#1c2440") + yol("M-10-2C-16-28-11-46 0-46S16-28 10-2z", "#f3f8fb") + daire(0, -58, 13, "#1c2440") + yol("M-9-54C-9-63-1-62 0-57 1-62 9-63 9-54 6-47-6-47-9-54z", "#f3f8fb") + daire(-4, -57, 2, "#1c2440") + daire(4, -57, 2, "#1c2440") + yol("M-4-53H4L0-46z", "#ffb055") + yol("M-17-40C-27-28-27-16-23-10L-16-20zM17-40C27-28 27-16 23-10L16-20z", "#1c2440") + yol("M-12 0h10l-2 5h-9zM2 0h10l1 5H4z", "#ffb055"), f"translate({x} {y}) scale({b * yon} {b})")
def buzul():
    r = random.Random(7); c = '<defs><linearGradient id="a" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="#8df0c0" stop-opacity=".95"/><stop offset=".4" stop-color="#58c98e" stop-opacity=".5"/><stop offset="1" stop-color="#7a6fd0" stop-opacity="0"/></linearGradient><linearGradient id="b" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="#c7a6ff" stop-opacity=".8"/><stop offset="1" stop-color="#6a63c8" stop-opacity="0"/></linearGradient></defs>'
    c += kutu(0, 0, 1600, 900, "#0e1c1a")
    for y, f in ((120, "#102c22"), (240, "#14412c"), (350, "#1a5538"), (440, "#246c46")): c += bant(r, y, 10, f, 200)
    for _ in range(120): c += daire(r.uniform(0, 1600), r.uniform(4, 400), r.uniform(.8, 2.2), "#eaf4ff", round(r.uniform(.35, 1), 2))
    c += perde(r, lambda x: 286 + 40 * math.sin(x / 190 + 1.2) - x * .04, lambda x: 250 + 50 * math.sin(x / 260), "b") + perde(r, lambda x: 402 + 52 * math.sin(x / 215) - 20 * math.sin(x / 92) - x * .06, lambda x: 330 + 60 * math.sin(x / 300 + 2), "a")
    for ust, dip in (([(-20, 476), (70, 408), (150, 474), (240, 384), (330, 468), (420, 432), (560, 560)], "#1d4a45"), ([(1100, 560), (1210, 444), (1290, 494), (1400, 392), (1500, 478), (1620, 424)], "#1d4a45")):
        c += cok([(ust[0][0], 560), *ust, (ust[-1][0], 560)], dip)
        for i in range(1, len(ust) - 1):
            (ax, ay), (bx, by), (dx, dy) = ust[i - 1], ust[i], ust[i + 1]
            if by > ay or by > dy: continue
            s = lambda k, X, Y: (bx + (X - bx) * k, by + (Y - by) * k)  # sırt boyunca aşağı
            c += cok([(bx, by), (dx, dy), (bx + (dx - bx) * .62, 560), (bx + 14, 560), (bx - 6, by + 70)], "#163b38")
            c += cok([(bx, by), s(.62, ax, ay), (bx - 26, by + 30), (bx - 14, by + 52), (bx - 4, by + 34)], "#e3f1f4") + cok([(bx, by), (bx - 4, by + 34), (bx + 12, by + 50), (bx + 22, by + 32), s(.58, dx, dy)], "#a9cdd6")
    c += kutu(0, 556, 1600, 344, "#257348")
    for y, f in ((588, "#1f643e"), (640, "#1a5534"), (712, "#15462b"), (800, "#103722")): c += bant(r, y, 5, f, 80)
    c += "".join(hap(r.uniform(0, 1600), y, r.uniform(40, 170), 6, r.choice(("#8df0c0", "#5fc9a0", "#b39cf0")), round(.62 - (y - 560) / 620, 2)) for y in range(566, 860, 9) for _ in (0, 1))
    # büyük buzdağı: üstte aydınlık yüzler, altta suyun içindeki kısmı
    c += cok([(560, 640), (1130, 640), (1060, 760), (960, 838), (820, 872), (690, 806), (610, 720)], "#3b9186", .75) + cok([(800, 640), (1130, 640), (1060, 760), (960, 838), (860, 760)], "#57ab9c", .55) + cok([(690, 806), (610, 720), (560, 640), (700, 640), (760, 740)], "#2a7a6d", .6)
    c += cok([(548, 644), (606, 540), (660, 512), (700, 402), (768, 330), (806, 262), (862, 340), (906, 372), (956, 448), (1030, 520), (1066, 560), (1142, 644)], "#d9edf4")
    for p, f in (([(806, 262), (862, 340), (838, 470), (780, 420), (768, 330)], "#f7fcfd"), ([(862, 340), (906, 372), (956, 448), (900, 540), (838, 470)], "#a4cfe0"), ([(700, 402), (768, 330), (780, 420), (730, 520), (660, 512)], "#eef8fb"), ([(606, 540), (660, 512), (730, 520), (690, 644), (548, 644)], "#c3e2ed"), ([(838, 470), (900, 540), (870, 644), (690, 644), (730, 520), (780, 420)], "#b3d9e7"), ([(956, 448), (1030, 520), (1000, 600), (900, 540)], "#7fb4cd"), ([(900, 540), (1000, 600), (1066, 560), (1142, 644), (870, 644)], "#8fc1d6"), ([(1030, 520), (1066, 560), (1000, 600)], "#6aa3c0")): c += cok(p, f)
    c += ciz("M730 520L762 566 742 612M900 540L884 584 912 612", "#7fb4cd", 4) + hap(845, 648, 640, 8, "#e8f6fa", .9) + hap(700, 662, 180, 5, "#e8f6fa", .5) + hap(1010, 666, 210, 5, "#e8f6fa", .5)
    # küçük buzlar
    c += cok([(210, 676), (252, 600), (292, 578), (344, 634), (392, 676)], "#d9edf4") + cok([(292, 578), (344, 634), (392, 676), (312, 676)], "#8fc1d6") + cok([(212, 684), (388, 684), (330, 742), (270, 734)], "#3b9186", .7) + hap(300, 680, 236, 6, "#e8f6fa", .85)
    c += cok([(1310, 640), (1350, 584), (1396, 604), (1448, 640)], "#d9edf4") + cok([(1350, 584), (1396, 604), (1448, 640), (1372, 640)], "#8fc1d6") + hap(1380, 643, 176, 5, "#e8f6fa", .8)
    # öndeki buz ve penguenler
    c += cok([(1010, 846), (1070, 800), (1420, 790), (1540, 812), (1620, 806), (1620, 900), (1040, 900)], "#7fb4cd") + cok([(1010, 846), (1070, 800), (1420, 790), (1540, 812), (1620, 806), (1620, 832), (1500, 846), (1240, 836)], "#eef8fb") + hap(1010, 868, 90, 6, "#e8f6fa", .7)
    c += penguen(1236, 822, 1.05) + penguen(1300, 814, .9, -1) + penguen(1352, 820, .56) + penguen(1488, 820, 1, -1)
    # kırmızı kayık
    c += g(yol("M-66 0C-40 10 40 10 66 0L48 30H-46z", "#e0525a") + yol("M-66 0C-40 10 40 10 66 0L62 8C38 18-38 18-62 8z", "#ffb4ab") + ciz("M8 4L62 40", "#f3e3cf", 5) + yol("M-22 4C-22-30 14-30 14 4z", "#ffc46b") + daire(-4, -34, 12, "#ffd9c0") + yol("M-18-36C-16-56 10-56 10-36z", "#257348") + hap(-4, -36, 32, 6, "#eaf4ff"), "translate(470 770)") + hap(470, 804, 170, 5, "#7fe3c0", .6)
    return c + balik(1100, 826, .32, aci=8)

# ---------------------------------------------------------------- Pencere: yağmurlu cam, önünde fanus
def pencere():
    r = random.Random(17); D = "#dcc9ea"; c = kutu(0, 0, 1600, 900, "#5d4a78") + "".join(kutu(x, 0, 40, 900, "#56446f") for x in range(0, 1600, 80))
    # camın dışı
    v = kutu(0, 0, 1040, 640, "#a99bcf")
    for y, f in ((110, "#b9a9d8"), (230, "#cbb7de"), (340, "#e0c5df"), (430, "#f0d2d8")): v += bant(r, y, 12, f, 160)
    v += daire(700, 330, 120, "#ffe7d6", .25) + daire(700, 330, 74, "#ffe7d6", .75) + bulut(r, 250, 150, 440, "#8f82ba", .9, 3, 40) + bulut(r, 800, 120, 460, "#9a8cc3", .9, 3, 40) + bulut(r, 520, 250, 300, "#c5b3dc", .9, 2, 26)
    v += yol(yumusak([(-20, 500), (160, 440), (330, 486), (520, 430), (740, 480), (900, 436), (1060, 470)]) + "L1060 640L-20 640z", "#a08fc4") + yol(yumusak([(-20, 540), (200, 500), (420, 536), (640, 496), (860, 540), (1060, 510)]) + "L1060 640L-20 640z", "#8776b0")
    q = random.Random(5); x = -20
    while x < 1060:
        w = q.randint(54, 96); h = q.randint(60, 150); f = q.choice(("#6b5a94", "#75639e", "#625189")); v += kutu(x, 640 - h, w, h, f) + (cok([(x - 5, 641 - h), (x + w / 2, 640 - h - w * .42), (x + w + 5, 641 - h)], "#4f3f74") if q.random() < .7 else kutu(x - 3, 632 - h, w + 6, 10, "#4f3f74"))
        for wy in range(640 - h + 14, 612, 30):
            for wx in range(x + 11, x + w - 16, 22): v += kutu(wx, wy, 11, 15, "#ffd9a0" if q.random() < .42 else "#54447a")
        x += w + q.choice((0, 0, 5))
    v += "".join(ciz(f"M{N(a)} {N(b)}l{N(-u * .28)} {N(u)}", "#f3ecfa", 2.4, .5) for a, b, u in ((r.uniform(0, 1100), r.uniform(-20, 620), r.uniform(16, 40)) for _ in range(120)))
    for _ in range(150): a, b, u = r.uniform(6, 1034), r.uniform(6, 630), r.uniform(1.3, 3.8); v += elips(a, b, u, u * 1.2, "#f8f3fc", round(r.uniform(.35, .8), 2))
    for _ in range(9): a, b, u = r.uniform(30, 1010), r.uniform(20, 380), r.uniform(60, 170); v += yol(f"M{N(a)} {N(b)}C{N(a + 3)} {N(b + u * .3)} {N(a - 4)} {N(b + u * .6)} {N(a - 3.4)} {N(b + u)}Q{N(a)} {N(b + u + 7)} {N(a + 3.4)} {N(b + u)}C{N(a + 4)} {N(b + u * .6)} {N(a + 5)} {N(b + u * .3)} {N(a)} {N(b)}z", "#f8f3fc", .42)
    c += kutu(262, 34, 1076, 688, "#3b2d52", 10) + '<clipPath id="c"><rect x="280" y="52" width="1040" height="640"/></clipPath>' + f'<g clip-path="url(#c)"><g transform="translate(280 52)">{v}</g></g>'
    c += ciz("M800 52V692M280 300H1320", "#f3e8f8", 18) + '<rect x="271" y="43" width="1058" height="658" rx="6" fill="none" stroke="#f3e8f8" stroke-width="20"/>' + ciz("M812 62V690M282 312H1318", "#c7b3dc", 4)
    # perdeler
    for t, s in ((0, 1), (1600, -1)):
        p = "".join(yol(f"M{i * 46 - (12 if i == 0 else 0)} 0C{i * 46 + 10 - (24 if i == 0 else 0)} 220 {i * 38 + (24 if i % 2 else -12)} 470 {i * 27 - (12 if i == 0 else 0)} 640C{i * 27 + 14} 700 {i * 40} 790 {i * 44 - (12 if i == 0 else 0)} 910H{i * 44 + 60}C{i * 40 + 58} 790 {i * 27 + 40} 700 {i * 27 + 34} 640C{i * 38 + 60} 470 {i * 46 + 60} 220 {i * 46 + 52} 0z", ("#e58f86", "#d67c7c", "#ee9f91")[i % 3]) for i in range(6))
        c += g(p + kutu(-10, 622, 190, 30, "#ffc7a0", 12) + kutu(-10, 0, 330, 20, "#8a4a62"), f"translate({t} 0) scale({s} 1)")
    c += hap(800, 12, 1640, 16, "#c79a5b") + daire(330, 12, 13, "#c79a5b") + daire(1270, 12, 13, "#c79a5b")
    # pervaz
    c += kutu(150, 716, 1300, 40, "#f3e8f8", 6) + kutu(150, 744, 1300, 14, "#c7b3dc", 6) + kutu(190, 758, 1220, 142, "#4b3a65") + "".join(kutu(230 + i * 292, 784, 250, 130, "#564373", 6) for i in range(4))
    c += elips(800, 722, 190, 9, "#8a75a8", .5)
    # fanus
    bw = "M676 432C592 470 560 548 590 626C606 672 652 712 706 722H894C948 712 994 672 1010 626C1040 548 1008 470 924 432z"
    c += f'<clipPath id="d"><path d="{bw}"/></clipPath>' + yol(bw, "#f1f7fb", .55) + '<g clip-path="url(#d)">' + yol(yumusak([(540, 506), (620, 494), (700, 508), (790, 494), (880, 508), (970, 494), (1060, 506)]) + "V740H540z", "#4aa3c4") + yol(yumusak([(540, 524), (620, 512), (700, 528), (790, 512), (880, 528), (970, 512), (1060, 524)]) + "V740H540z", "#348bb0") + bant(random.Random(3), 690, 7, "#e8c796", 60) + "".join(daire(r.uniform(610, 990), r.uniform(700, 720), r.uniform(4, 8), r.choice(("#d6a86f", "#f3dcb4", "#c98f79"))) for _ in range(34)) + yosun(r, 650, 712, 150, "#2f8f78", "#46ab8a") + yosun(r, 958, 712, 116, "#2f8f78", "#46ab8a") + yol("M846 700v-44a30 30 0 0 1 60 0v44h-16v-40a14 14 0 0 0-28 0v40z", "#c5667b") + yol("M838 660l38-34 38 34z", "#8a3f5c") + "</g>"
    c += balik(782, 606, 1.25, yuzgec="#e06a50") + "".join(f'<circle cx="{a}" cy="{b}" r="{k}" fill="none" stroke="#eafaff" stroke-width="3" opacity=".9"/>' for a, b, k in ((700, 580, 7), (690, 556, 5), (702, 534, 4)))
    c += ciz(bw.rstrip("z"), "#fbf8ff", 9) + elips(800, 432, 126, 17, "#d9ebf5") + f'<ellipse cx="800" cy="432" rx="126" ry="17" fill="none" stroke="#fbf8ff" stroke-width="9"/>' + ciz("M612 556C602 592 608 626 626 652", "#fff", 11, .9) + ciz("M640 670l10 10", "#fff", 11, .9)
    # kitaplar, bardak, saksı
    for y, w, x, f, k in ((694, 190, 372, "#c5667b", "#ffd9c0"), (668, 168, 384, "#4f7fae", "#e8f1fa"), (644, 176, 372, "#e5b063", "#fff0cf")): c += kutu(x, y, w, 24, f, 4) + kutu(x + 8, y + 5, w - 8, 14, k) + kutu(x, y, 34, 24, f, 4)
    c += yol("M420 588h62v40a18 18 0 0 1-18 18h-26a18 18 0 0 1-18-18z", "#f8f3fc") + ciz("M484 598c22-2 22 32-2 32", "#f8f3fc", 8) + elips(451, 590, 31, 6, "#7a4a4a") + ciz(yumusak([(440, 574), (432, 556), (446, 540), (438, 520)]), "#fff", 6, .6) + ciz(yumusak([(462, 572), (470, 554), (456, 540), (464, 524)]), "#fff", 6, .5)
    c += "".join(yol(f"M1166 634Q{N(1166 + math.cos(a) * u * .4 - 24)} {N(634 + math.sin(a) * u * .6)} {N(1166 + math.cos(a) * u)} {N(634 + math.sin(a) * u)}Q{N(1166 + math.cos(a) * u * .6 + 26)} {N(634 + math.sin(a) * u * .36)} 1174 634z", f) for a, u, f in ((-2.7, 130, "#3f8f74"), (-2.3, 170, "#57a884"), (-1.95, 200, "#3f8f74"), (-1.57, 226, "#6cbb93"), (-1.2, 204, "#57a884"), (-.85, 168, "#3f8f74"), (-.45, 128, "#57a884"))) + cok([(1108, 640), (1232, 640), (1214, 718), (1126, 718)], "#d9785f") + kutu(1100, 624, 140, 24, "#ea9276", 5) + cok([(1196, 648), (1231, 648), (1214, 718), (1190, 718)], "#b95f50")
    return c

if __name__ == "__main__":
    k = os.path.join(os.path.dirname(os.path.abspath(__file__)), "manzara"); os.makedirs(k, exist_ok=True)
    for ad, f in dict(fener=fener, mercan=mercan, derin=derin, gece=gece, buzul=buzul, pencere=pencere).items():
        s = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 900" width="1600" height="900" preserveAspectRatio="xMidYMid slice">{f()}</svg>\n'; open(f"{k}/{ad}.svg", "w").write(s); print(ad, len(s) // 1024, "KB")
