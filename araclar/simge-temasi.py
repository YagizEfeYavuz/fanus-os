#!/usr/bin/env python3
"""Fanus simge teması: menü düğmelerindeki dağıtım/masaüstü logolarının yerine fanus gelir, kalan bütün simgeler Papirus'tandır.
   simge-temasi.py      (profil/ortak/airootfs/usr/share/icons/Fanus klasörünü yazar)"""
import os, shutil, sys
kok = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, kok + "/araclar")
from simgeler import fanus
from shapely.geometry.polygon import orient
P = kok + "/profil/ortak/airootfs/usr/share"; H = P + "/icons/Fanus"
RENKLI = """fanus start-here start-here-kde start-here-kde-plasma start-here-lxqt start-here-gnome distributor-logo distributor-logo-archlinux distributor-logo-cachyos
archlinux cachyos mate-panel-main-menu gnome-main-menu main-menu org.xfce.panel.applicationsmenu org.xfce.panel.whiskermenu xfce4-whiskermenu cinnamon-menu
com.system76.CosmicAppLibrary""".split()
SADE = "fanus-symbolic start-here-symbolic start-here-kde-plasma-symbolic distributor-logo-symbolic cinnamon-symbolic budgie-menu-symbolic".split()
if os.path.isdir(H): shutil.rmtree(H)
for d in ("scalable/apps", "scalable/places", "symbolic/apps", "symbolic/places"): os.makedirs(f"{H}/{d}")
renkli = open(P + "/pixmaps/fanus.svg").read()
yol = ""
for g in getattr(fanus(), "geoms", [fanus()]):
    for h in (g.exterior, *g.interiors): yol += "M" + "L".join(f"{x:.2f} {24 - y:.2f}" for x, y in h.simplify(.03).coords[:-1]) + "Z"
sade = f'<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24"><path fill="#bebebe" fill-rule="evenodd" d="{yol}"/></svg>\n'
for ad, ic, adlar in (("scalable", renkli, RENKLI), ("symbolic", sade, SADE)):
    for d in ("apps", "places"):
        ilk = f"{H}/{ad}/{d}/{adlar[0]}.svg"; open(ilk, "w").write(ic)
        for a in adlar[1:]: os.symlink(adlar[0] + ".svg", f"{H}/{ad}/{d}/{a}.svg")
bolum = lambda d, b: f"\n[{d}]\nContext={'Applications' if d.endswith('apps') else 'Places'}\nSize={b}\nMinSize=8\nMaxSize=512\nType=Scalable\n"
open(H + "/index.theme", "w").write("[Icon Theme]\nName=Fanus\nComment=Fanus OS\nFollowsColorScheme=true\nInherits=Papirus-Dark,breeze-dark,Adwaita,hicolor\nDirectories=scalable/apps,scalable/places,symbolic/apps,symbolic/places\n"
    + bolum("scalable/apps", 48) + bolum("scalable/places", 48) + bolum("symbolic/apps", 16) + bolum("symbolic/places", 16))
