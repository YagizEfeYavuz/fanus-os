hata=0
ok() { if "${@:2}" >/dev/null 2>&1; then echo "  tamam  $1"; else echo "  HATA   $1"; hata=1; fi; }
yok() { if "${@:2}" >/dev/null 2>&1; then echo "  HATA   $1"; hata=1; else echo "  tamam  $1"; fi; }
kok="$(dirname -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")")"
tmp="$(mktemp -d)"; trap 'rm -rf -- "$tmp"' EXIT
