#!/usr/bin/env python3
"""Kurucunun ülke/saat dilimi ve klavye listesini üretir: yer.py > kurucu/yer.json
   Kaynak: tzdata (zone.tab, iso3166.tab), xkeyboard-config (evdev.lst ve çevirileri), systemd (kbd-model-map).
   Gerekenler: xkbcli, node (ülke adlarının Türkçesi için), kbd."""
import gettext, glob, json, os, re, subprocess, sys
KOK = os.environ.get("KOK", "")
oku = lambda p: open(KOK + p, encoding="utf-8").read().splitlines()

# Ülkeler ve saat dilimleri
ad = dict(l.split("\t")[:2] for l in oku("/usr/share/zoneinfo/iso3166.tab") if l and l[0] != "#")
dilim = {}
for l in oku("/usr/share/zoneinfo/zone.tab"):
    if l and l[0] != "#": a = l.split("\t"); dilim.setdefault(a[0], []).append(a[2])
js = "const o={};for(const k of %s){o[k]=[new Intl.DisplayNames('tr',{type:'region'}).of(k),new Intl.DisplayNames('en',{type:'region'}).of(k)]}console.log(JSON.stringify(o))" % json.dumps(sorted(dilim))
adlar = json.loads(subprocess.run(["node", "-e", js], capture_output=True, text=True, check=True).stdout)
adlar["TR"] = ["Türkiye", "Türkiye"]
bolge = [{"k": k, "tr": adlar[k][0], "en": adlar[k][1], "z": dilim[k]} for k in sorted(dilim, key=lambda k: adlar[k][1])]

# Klavyeler
xkb = next(p for p in ("/usr/share/xkeyboard-config-2", "/usr/share/X11/xkb") if os.path.exists(KOK + p + "/rules/evdev.lst"))
bolum, duzen, cesit = None, {}, []
for l in oku(xkb + "/rules/evdev.lst"):
    if l.startswith("!"): bolum = l[1:].strip(); continue
    m = re.match(r"\s+(\S+)\s+(.*)", l)
    if not m: continue
    if bolum == "layout" and m[1] != "custom": duzen[m[1]] = m[2]
    elif bolum == "variant":
        d, a = m[2].split(": ", 1); cesit.append((d, m[1], a))
mo = next(p for p in ("xkeyboard-config-2", "xkeyboard-config") if os.path.exists(f"{KOK}/usr/share/locale/tr/LC_MESSAGES/{p}.mo"))
cev = gettext.GNUTranslations(open(f"{KOK}/usr/share/locale/tr/LC_MESSAGES/{mo}.mo", "rb")).gettext
konsol = {}  # (düzen, çeşit) -> konsol tuş haritası
var = {re.sub(r"\.map(\.gz)?$", "", os.path.basename(f)) for f in glob.glob(KOK + "/usr/share/kbd/keymaps/**/*.map*", recursive=True)}
for l in oku("/usr/share/systemd/kbd-model-map"):
    a = l.split()
    if len(a) >= 4 and l[0] != "#" and a[0] in var: konsol.setdefault((a[1].split(",")[0], "" if a[3] == "-" else a[3].split(",")[0]), a[0])
def latin(d, c):
    """Düzen a-z harflerini doğrudan yazabiliyor mu? Yazamıyorsa yanına ABD düzeni eklenir, yoksa parola girilemez."""
    s = subprocess.run(["xkbcli", "compile-keymap", "--layout", d, *(["--variant", c] if c else [])], capture_output=True, text=True)
    if s.returncode: return None
    b = set()
    for x in re.findall(r"key <\w+>\s*\{([^}]*)\}", s.stdout):
        m = re.search(r"(?:^|=)\s*\[\s*(\w+)", x); b.add(m[1] if m else "")
    return len(b & set("abcdefghijklmnopqrstuvwxyz")) == 26
klavye = []
for d, c, a in [(d, "", a) for d, a in duzen.items()] + cesit:
    n = latin(d, c)
    if n is None: print("derlenmedi, atlandı:", d, c, file=sys.stderr); continue
    klavye.append({"k": d + (":" + c if c else ""), "tr": cev(a), "en": a, "c": (konsol.get((d, c)) or konsol.get((d, "")) or "us") if n else "us", **({} if n else {"n": 1})})
klavye.sort(key=lambda x: (x["en"], x["k"]))
for x in klavye:
    if x["k"] == "tr": x["tr"], x["en"] = "Türkçe Q", "Turkish Q"
    if x["k"] == "tr:f": x["tr"], x["en"], x["c"] = "Türkçe F", "Turkish F", "trf"
json.dump({"bolge": bolge, "klavye": klavye}, sys.stdout, ensure_ascii=False, separators=(",", ":")); print()
