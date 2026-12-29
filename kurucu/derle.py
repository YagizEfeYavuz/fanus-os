#!/usr/bin/env python3
"""Kurucunun ekranını üretir: derle.py taslak <çıktı> | gercek <çıktı>"""
import json, os, re, sys
k = os.path.dirname(os.path.abspath(__file__)); tur, cikti = sys.argv[1:3]
h = open(k + "/index.html").read().replace("__MASCOT__", json.load(open(k + "/maskot.json"))["maskot"])
if tur == "gercek":  # Rubik sistemde kurulu; pencere ağa hiç çıkmaz
    h = re.sub(r'<link rel="stylesheet"[^>]*>\n?|<meta name="claude:search"[^>]*>\n?', "", h).replace("<title>Fanus OS kurulum taslağı</title>", "<title>Fanus OS</title>")
    assert "http://" not in h.replace("http://www.w3.org", "") and "https://" not in h
open(cikti, "w").write(h)
