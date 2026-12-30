#!/usr/bin/env bash
# Fanusshell'i kendi kurucusuyla geçici bir eve kurar, airootfs'e skel olarak taşır.
#   skel.sh <airootfs>
set -euo pipefail
root="$(readlink -f -- "$1")" surum=v1.5.2 depo=https://github.com/YagizEfeYavuz/Fanusshell.git
ev="$(mktemp -d)"; trap 'rm -rf -- "$ev"' EXIT
# Hyprland root olarak ayar denetlemez: iş yetkisiz bir kullanıcıyla yapılır.
yetkisiz=(); ((EUID)) || { yetkisiz=(setpriv --reuid=65534 --regid=65534 --clear-groups); chown 65534:65534 "$ev"; }
export HOME="$ev" XDG_RUNTIME_DIR="$ev/.run" SHELL=/bin/bash
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME
"${yetkisiz[@]}" mkdir -m700 "$ev/.run"
"${yetkisiz[@]}" cp /etc/skel/.bash* "$ev/"
# fish dosyaları kurucudan önce yerinde olsun: Fanusshell starship'i config.fish'e kendisi bağlar.
cp -rT "$(dirname -- "$(readlink -f -- "$0")")/profil/ortak/skel" "$ev"; ((EUID)) || chown -R 65534:65534 "$ev"
"${yetkisiz[@]}" git clone -q --branch main "$depo" "$ev/Fanusshell"
"${yetkisiz[@]}" git -C "$ev/Fanusshell" reset -q --hard "refs/tags/$surum"
"${yetkisiz[@]}" bash "$ev/Fanusshell/scripts/install.sh" --no-deps </dev/null
ln -sfn ../../Fanusshell/scripts/fanusshell "$ev/.local/bin/fanusshell"
cat >>"$ev/.config/hypr/user.lua" <<'LUA'

-- Fanus OS: yavaş açılışta duvar kâğıdı yetişmezse yeniden dener; ilk oturumda Fanus Merkez'i açar.
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/fanus/duvar-denetle")
    hl.exec_cmd("/usr/lib/fanus/merkez --ilk")
end)
hl.window_rule({ name = "fanus-merkez", match = { title = "^Fanus Merkez$" }, float = true, center = true })
-- Parola soran işler Fanus Merkez'in arkasında kalmasın. Hyprland başlığın tamamını eşleştirir, sondaki .* bu yüzden gerekli.
hl.window_rule({ name = "fanus-is", match = { title = "^Fanus: .*$" }, float = true, center = true })
LUA
rm -rf -- "$ev/.local/share/fanusshell-backups" "$ev/.local/share/fanusshell-original" "$ev/.cache" "$ev/.run"
printf -- '-- Klavye düzeni (hyprland kb_layout / kb_variant).\nreturn { layout = "tr", variant = "" }\n' >"$ev/.config/hypr/keyboard.lua"
# Dört özgün manzara: ayarlarda hazır resimler arasında görünür, giriş ekranı renkleri şimdiden üretilir.
paylas="$(dirname -- "$(readlink -f -- "$0")")/profil/ortak/airootfs/usr/share"
cp "$paylas"/backgrounds/fanus/*.jpg "$ev/.local/share/fanusshell/wallpapers/"
mkdir -p "$root/usr/share/fanus/giris"
alanlar='"primary=\(.primary)","onPrimary=\(.on_primary)","surface=\(.surface)","onSurface=\(.on_surface)","onSurfaceVariant=\(.on_surface_variant)","secondaryContainer=\(.secondary_container)","onSecondaryContainer=\(.on_secondary_container)","error=\(.error)"'
for r in "$paylas"/backgrounds/fanus/*.jpg; do
    bash "$paylas/../../../../../renk/uret.sh" "$r" "$root/usr/share/fanus/renk/$(basename "$r" .jpg)"
    renk="$(matugen image "$r" -m dark -t scheme-tonal-spot --source-color-index 0 -j hex --dry-run -q 2>/dev/null)" || true
    [[ -n $renk ]] || { echo "matugen renk üretmedi: $r" >&2; exit 1; }
    { echo '[General]'; echo 'background=background.jpg'; jq -r '.colors | with_entries(.value |= (.dark.color? // .dark // .default.color? // .default)) | '"$alanlar" <<<"$renk"; echo 'lang=tr'; } >"$root/usr/share/fanus/giris/$(basename "$r" .jpg).conf"
done
mkdir -p "$root/etc/skel"
cp -a "$ev/." "$root/etc/skel/"
((EUID)) || chown -hR 0:0 "$root/etc/skel"
chmod 755 "$root/etc/skel"
# Giriş ekranı teması (scripts/sddm.sh build ile aynı alanlar)
tema="$root/usr/share/sddm/themes/fanusshell"; mkdir -p "$tema"
cp "$ev"/Fanusshell/sddm/fanusshell/* "$tema/"
cp "$ev/Fanusshell/wallpapers/default.jpg" "$tema/background.jpg"
{ echo '[General]'; echo 'background=background.jpg'
  jq -r '"primary=\(.primary)","onPrimary=\(.on_primary)","surface=\(.surface)","onSurface=\(.on_surface)","onSurfaceVariant=\(.on_surface_variant)","secondaryContainer=\(.secondary_container)","onSecondaryContainer=\(.on_secondary_container)","error=\(.error)"' "$ev/Fanusshell/hypr/colors.json"
  echo 'lang=tr'; } >"$tema/theme.conf.user"
# Rubik: Arch depolarında yok (SIL Open Font License)
f="$root/usr/share/fonts/fanus" t="$root/usr/share/licenses/rubik"; mkdir -p "$f" "$t"
gf=https://raw.githubusercontent.com/google/fonts/main/ofl/rubik
curl -fsSL -o "$f/Rubik.ttf" "$gf/Rubik%5Bwght%5D.ttf"
curl -fsSL -o "$t/OFL.txt" "$gf/OFL.txt"
chmod -R u=rwX,go=rX "$tema" "$f" "$t"
