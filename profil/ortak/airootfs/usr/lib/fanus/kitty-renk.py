#!/usr/bin/env python3
"""kitty renkleri: Fanusshell'in o anki paletinden zemin ve yazı, üstüne sabit on altı renk. Palet yoksa Fener manzarası."""
import json, os, re
r = {"background": "#19120e", "foreground": "#f0dfd8", "primary": "#ffb691", "on_primary": "#532200", "surface_container": "#271e19", "outline": "#a08d84"}
try:
    y = os.path.join(os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"), "fanusshell/colors.json")
    with open(y) as f: p = json.load(f)
    p = {k: v for k, v in p.items() if isinstance(v, str) and re.fullmatch(r"#[0-9a-fA-F]{6}", v)}
    al = lambda *a: next((p[k] for k in a if k in p), None)
    yeni = {"background": al("surface", "background"), "foreground": al("onSurface", "on_surface"), "primary": al("primary"), "on_primary": al("onPrimary", "on_primary"),
            "surface_container": al("surfaceContainer", "surface_container"), "outline": al("outline")}
    if yeni["background"] and yeni["foreground"]: r.update({k: v for k, v in yeni.items() if v})
except (OSError, ValueError, AttributeError): pass
acik = sum(int(r["background"][i:i + 2], 16) * k for i, k in ((1, .3), (3, .59), (5, .11))) > 128
koyu = ("#3b3633", "#f07f78", "#93cf9b", "#efc77a", "#84b6db", "#cda5e0", "#82cdc6", "#d9d0ca", "#7d746f", "#ff9c94", "#acdfb2", "#fbd999", "#a3cbea", "#dfc0ee", "#a2ded8", "#fbf4ef")
gun = ("#2b2725", "#a8322b", "#2f6b3a", "#7a5600", "#27608c", "#77448f", "#1d6a64", "#6b635e", "#5b534f", "#8f1f1a", "#1f5529", "#614300", "#164b72", "#5f2f76", "#0c534e", "#3d3734")
print("\n".join([f"background {r['background']}", f"foreground {r['foreground']}", f"cursor {r['primary']}", f"cursor_text_color {r['on_primary']}", f"selection_background {r['primary']}", f"selection_foreground {r['on_primary']}",
    f"url_color {r['primary']}", f"active_tab_background {r['primary']}", f"active_tab_foreground {r['on_primary']}", f"inactive_tab_background {r['surface_container']}", f"inactive_tab_foreground {r['foreground']}",
    f"active_border_color {r['primary']}", f"inactive_border_color {r['outline']}"] + [f"color{i} {c}" for i, c in enumerate(gun if acik else koyu)]))
