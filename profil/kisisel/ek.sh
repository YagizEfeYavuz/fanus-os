#!/usr/bin/env bash
# Kişisel ISO'nun ekleri: Fanus Müzik (kplay-gui) ve dock'ta Claude.   ek.sh <airootfs>
set -euo pipefail
kok="$(readlink -f -- "$1")" surum=b8b68560a6777bc7766aca6e432b17714498a019
g="$(mktemp -d)"; trap 'rm -rf -- "$g"' EXIT
git clone -q https://github.com/YagizEfeYavuz/kplay-gui.git "$g/m"; git -C "$g/m" checkout -q "$surum"
mkdir -p "$kok"/usr/{lib/music-gui,bin,share/{applications,metainfo,licenses/music-gui,icons/hicolor/scalable/apps}}
cp -r "$g/m/kplay_gui" "$kok/usr/lib/music-gui/"
printf '#!/bin/sh\nPYTHONPATH=/usr/lib/music-gui exec python3 -P -m kplay_gui "$@"\n' >"$kok/usr/lib/music-gui/music-gui.sh"
sed 's/^Name=Music$/Name=Fanus Müzik/; s#^Exec=music-gui#Exec=sh /usr/lib/music-gui/music-gui.sh#' "$g/m/packaging/local.kplay.Music.desktop" >"$kok/usr/share/applications/local.kplay.Music.desktop"
cp "$g/m/data/local.kplay.Music.svg" "$kok/usr/share/icons/hicolor/scalable/apps/"
cp "$g/m/data/local.kplay.Music.metainfo.xml" "$kok/usr/share/metainfo/"
cp "$g/m/LICENSE" "$g/m/packaging/THIRD-PARTY-NOTICES.txt" "$kok/usr/share/licenses/music-gui/"
mkdir -p "$kok/etc/skel/.config/fanusshell"
printf '{\n    "pinned": ["firefox", "com.anthropic.Claude", "kitty", "org.gnome.Nautilus", "code-oss", "local.kplay.Music"]\n}\n' >"$kok/etc/skel/.config/fanusshell/dock.json"
# fish ve kitty alışkanlıkları
cp -rT "$(dirname -- "$(readlink -f -- "$0")")/skel" "$kok/etc/skel"
