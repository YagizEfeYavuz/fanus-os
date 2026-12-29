#!/usr/bin/env python3
"""Fanus Simgeler yazı tipini üretir: 24x24 ızgarada özgün deniz simgeleri.
   simgeler.py <çıktı.ttf>      (python-fonttools, python-shapely)"""
import math, sys
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from shapely.geometry import Point, LineString, Polygon, box
from shapely.geometry.polygon import orient
from shapely.ops import unary_union as birlestir
from shapely import affinity

C = lambda x, y, r: Point(x, y).buffer(r, 24)
L = lambda n, k=1.9: LineString(n).buffer(k / 2, 8)
P = Polygon
halka = lambda x, y, r, k=1.9: C(x, y, r).difference(C(x, y, r - k))
yay = lambda x, y, r, a, b, k=1.9: L([(x + r * math.cos(math.radians(a + (b - a) * i / 24)), y + r * math.sin(math.radians(a + (b - a) * i / 24))) for i in range(25)], k)
dalga = lambda y, a=1.5, f=0: [(2 + i * .5, y + a * math.sin((i * .5) / 20 * 4 * math.pi + f)) for i in range(41)]

def fanus():
    ic = C(12, 10.5, 9.6).intersection(box(0, 0, 24, 17.6))
    su = C(12, 10.5, 7).intersection(P([(0, 0), (24, 0)] + [(24 - x, 10.6 + .9 * math.sin(x / 24 * 4 * math.pi)) for x in range(25)]))
    return birlestir([ic.difference(C(12, 10.5, 7.8).intersection(box(0, 0, 24, 18))), su, L([(6.2, 19), (17.8, 19)], 2.2)]).difference(birlestir([C(14.6, 7.4, 1.1), C(11.4, 5.6, .8)]))
def istiridye():
    g = birlestir([P([(12 + 10.4 * math.cos(math.radians(t)) * (1 + .035 * math.cos(math.radians(t * 12))), 5.4 + 14 * math.sin(math.radians(t)) * (1 + .035 * math.cos(math.radians(t * 12)))) for t in range(0, 181, 3)]), P([(7, 2.4), (17, 2.4), (15.4, 6.5), (8.6, 6.5)])])
    return g.difference(birlestir([L([(12 + 2.4 * math.cos(math.radians(t)), 7.2 + 2.2 * math.sin(math.radians(t))), (12 + 8 * math.cos(math.radians(t)), 7 + 10.4 * math.sin(math.radians(t)))], 1.15) for t in (28, 59, 90, 121, 152)]))
def fener():
    kule = P([(8, 2), (16, 2), (14.6, 14), (9.4, 14)]).difference(birlestir([P([(6, 5.2), (18, 6.8), (18, 9.1), (6, 7.5)]), P([(6, 9.7), (18, 11.3), (18, 13.2), (6, 11.6)])]))
    return birlestir([kule, box(8.2, 14.6, 15.8, 16), box(9.8, 16.6, 14.2, 19.6), P([(8.8, 20.1), (15.2, 20.1), (12, 23)]), P([(16, 18.9), (22.5, 21.6), (22.5, 15.6), (16, 17.6)]), L([(1.8, 18.2), (7, 18.2)], 1.5)])
def sandik():
    kapak = P([(2.4, 13.4)] + [(12 + 9.6 * math.cos(math.radians(t)), 13.4 + 7 * math.sin(math.radians(t))) for t in range(180, -1, -5)])
    return birlestir([kapak, box(2.4, 3, 21.6, 11.8)]).difference(birlestir([box(5.3, 2, 6.6, 22), box(17.4, 2, 18.7, 22), box(9.3, 7.6, 14.7, 15.4)])).union(box(10.4, 8.8, 13.6, 14.2).difference(birlestir([C(12, 12, .9), box(11.6, 9.9, 12.4, 12)])))
def baloncuk(): return birlestir([halka(9, 9, 6.8), halka(18, 16.6, 4), halka(8.6, 20.2, 2.5, 1.5), yay(9, 9, 3.6, 110, 170, 1.5)])
def capa():
    return birlestir([halka(12, 19.6, 2.9), L([(12, 17), (12, 3.6)], 2.2), L([(7.2, 14.4), (16.8, 14.4)], 2.1), yay(12, 11.2, 8.4, 195, 345, 2.2), P([(1.6, 8), (6.8, 8.6), (3.3, 12.6)]), P([(22.4, 8), (17.2, 8.6), (20.7, 12.6)])])
def kumsaati():
    cam = birlestir([P([(5.6, 20), (18.4, 20), (13, 12), (18.4, 4), (5.6, 4), (11, 12)])])
    return birlestir([cam.difference(cam.buffer(-1.6, join_style=2)), P([(8.8, 16.2), (15.2, 16.2), (12, 11.6)]), P([(8.2, 5.2), (15.8, 5.2), (12, 9.2)]), L([(4.6, 21), (19.4, 21)], 2), L([(4.6, 3), (19.4, 3)], 2)])
def dalgalar(): return birlestir([L(dalga(y, 1.7, f), 2.2) for y, f in ((18, 0), (12, .9), (6, 1.8))])
def balik():
    g = birlestir([P([(2.4 + 15 * (i / 30), 12 + 6.6 * math.sin(math.pi * (i / 30)) ** .8) for i in range(31)] + [(2.4 + 15 * (i / 30), 12 - 6.6 * math.sin(math.pi * (i / 30)) ** .8) for i in range(30, -1, -1)]), P([(15, 12), (22.4, 18), (20.6, 12), (22.4, 6)]), P([(8, 17.6), (13.4, 21.4), (13, 16.6)])])
    return g.difference(birlestir([C(6.6, 13.4, 1.15), yay(6.4, 12, 4.6, -42, 42, 1.1), yay(10, 12, 4, -36, 36, 1)]))
def mercan():
    return birlestir([L([(12, 2.6), (12, 20.6)], 2.4), L([(12, 7), (6.4, 11), (6.4, 17.6)], 2.2), L([(6.4, 12.4), (3, 14.6), (3, 17.4)], 1.9), L([(12, 10), (17.6, 13.4), (17.6, 19.6)], 2.2), L([(17.6, 14.6), (21, 16.6)], 1.9), L([(12, 15), (8.9, 18), (8.9, 21)], 1.9), L([(6, 2.4), (18, 2.4)], 2.4)])
def yelkenli():
    return birlestir([P([(2, 7.6), (22, 7.6), (18.4, 3), (5.6, 3)]), P([(11.2, 9), (11.2, 22), (3.2, 9)]), P([(12.8, 9), (12.8, 19), (20.4, 9)])])
def simsek(): return P([(13.8, 22.5), (4.6, 10.6), (11, 10.6), (9.4, 1.5), (19.6, 14), (13, 14)])
def dumen():
    ks = [L([(12 + 2 * math.cos(math.radians(t)), 12 + 2 * math.sin(math.radians(t))), (12 + 10.4 * math.cos(math.radians(t)), 12 + 10.4 * math.sin(math.radians(t)))], 1.8) for t in range(0, 360, 45)]
    return birlestir([halka(12, 12, 7.4, 2), C(12, 12, 2.9), *ks]).difference(C(12, 12, 1.2))
def inci(): return C(12, 12, 6.2).difference(yay(12, 12, 3.8, 105, 165, 1.4))

SIMGE = [fanus, istiridye, fener, sandik, baloncuk, capa, kumsaati, dalgalar, balik, mercan, yelkenli, simsek, dumen, inci]
ILK = 0xF4F00  # Özel kullanım alanı; Nerd Fonts'un kullandığı aralığın dışında

def main(cikti):
    olcek = 1000 / 24
    def ciz(sekil):
        kalem = TTGlyphPen(None)
        if sekil is not None:
            sekil = affinity.scale(sekil.buffer(0), olcek, olcek, origin=(0, 0)); sekil = affinity.translate(sekil, 0, -120)
            for p in getattr(sekil, "geoms", [sekil]):
                p = orient(p.simplify(1.2), -1)
                for h in (p.exterior, *p.interiors):
                    n = [(round(x), round(y)) for x, y in h.coords[:-1]]
                    kalem.moveTo(n[0]); [kalem.lineTo(q) for q in n[1:]]; kalem.closePath()
        return kalem.glyph()
    adlar = [f.__name__ for f in SIMGE]
    fb = FontBuilder(1000, isTTF=True)
    fb.setupGlyphOrder([".notdef", "space", *adlar])
    fb.setupCharacterMap({32: "space", **{ILK + i: a for i, a in enumerate(adlar)}})
    g = {".notdef": ciz(box(3, 3, 21, 21).difference(box(5, 5, 19, 19))), "space": ciz(None), **{f.__name__: ciz(f()) for f in SIMGE}}
    fb.setupGlyf(g)
    fb.setupHorizontalMetrics({a: (1000, getattr(g[a], "xMin", 0) or 0) for a in g})
    fb.setupHorizontalHeader(ascent=900, descent=-200)
    fb.setupNameTable({"familyName": "Fanus Simgeler", "styleName": "Regular", "copyright": "Fanus OS, MIT"})
    fb.setupOS2(sTypoAscender=900, sTypoDescender=-200, usWinAscent=900, usWinDescent=200)
    fb.setupPost(); fb.save(cikti)

if __name__ == "__main__": main(sys.argv[1])
