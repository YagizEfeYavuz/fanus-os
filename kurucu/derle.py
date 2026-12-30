#!/usr/bin/env python3
"""Kurucunun ekranını üretir: derle.py taslak <çıktı> | gercek <çıktı>"""
import json, os, re, shutil, sys
k = os.path.dirname(os.path.abspath(__file__)); tur, cikti = sys.argv[1:3]
h = open(k + "/index.html").read().replace("__MASCOT__", json.load(open(k + "/maskot.json"))["maskot"])
if tur == "gercek":  # Rubik sistemde kurulu; pencere ağa hiç çıkmaz
    h = re.sub(r'<link rel="stylesheet"[^>]*>\n?|<meta name="claude:search"[^>]*>\n?', "", h).replace("<title>Fanus OS kurulum taslağı</title>", "<title>Fanus OS</title>")
    assert "http://" not in h.replace("http://www.w3.org", "") and "https://" not in h
# Hareketi azalt açıksa kayıtların ilk karesi gösterilir (onizleme/ad.jpg)
o = k + "/onizleme"; var = sorted(f[:-5] for f in os.listdir(o) if f.endswith(".webp")) if os.path.isdir(o) else []
h = h.replace("/*KAYITLAR*/[]", json.dumps(var))
assert h.count('/*YER*/{"bolge":[],"klavye":[]}') == 1; yer = open(k + "/yer.json").read().strip(); h = h.replace('/*YER*/{"bolge":[],"klavye":[]}', yer.replace("</", "<\\/"))
if tur == "gercek": shutil.copyfile(k + "/yer.json", os.path.join(os.path.dirname(os.path.abspath(cikti)), "yer.json"))
open(cikti, "w").write(h)
m = os.path.join(os.path.dirname(os.path.abspath(cikti)), "manzara"); shutil.copytree(k + "/manzara", m, dirs_exist_ok=True)
if var:
    hedef = os.path.join(os.path.dirname(os.path.abspath(cikti)), "onizleme"); shutil.copytree(o, hedef, dirs_exist_ok=True)
