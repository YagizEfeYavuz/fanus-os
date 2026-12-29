# Fanus OS fish teması
# Bütün renkler duvar kâğıdından gelir (Fanusshell'in colors.json dosyası). Duvar kâğıdı değişince
# yeni açılan terminal de değişir. Kendi ayarların için config.fish dosyasını kullan.
status is-interactive; or exit

set -g __fanus_dil en
string match -q 'tr*' -- "$LC_ALL$LC_MESSAGES$LANG"; and set -g __fanus_dil tr

function __fanus_palet --description 'Renkleri oku: ana, yazı, vurgu, sönük, hata, koyu zemin, açık yazı'
    set -g __fanus_p d0bcff cac4d0 efb8c8 938f99 f2b8b5 4f378b eaddff
    set -l dosya $HOME/.local/state/fanusshell/colors.json
    test -r $dosya; and command -q jq; or return 0
    set -l yeni (jq -r '.primary,.on_surface_variant,.tertiary,.outline,.error,.primary_container,.on_primary_container' $dosya 2>/dev/null | string match -r '^#?[0-9a-fA-F]{6}$' | string replace '#' '')
    test (count $yeni) -eq 7; and set -g __fanus_p $yeni
    return 0
end
__fanus_palet

# Yazarken: komut parlak, yanlış komut hata renginde, var olan dosya altı çizili.
set -g fish_color_command $__fanus_p[1] --bold
set -g fish_color_keyword $__fanus_p[1]
set -g fish_color_param $__fanus_p[2]
set -g fish_color_option $__fanus_p[2]
set -g fish_color_quote $__fanus_p[3]
set -g fish_color_redirection $__fanus_p[3]
set -g fish_color_operator $__fanus_p[3]
set -g fish_color_escape $__fanus_p[3]
set -g fish_color_comment $__fanus_p[4] --italics
set -g fish_color_autosuggestion $__fanus_p[4]
set -g fish_color_error $__fanus_p[5]
set -g fish_color_valid_path --underline
set -g fish_color_selection --background=$__fanus_p[6]
set -g fish_color_search_match --background=$__fanus_p[6]
# Tab listesi
set -g fish_pager_color_prefix $__fanus_p[1] --bold
set -g fish_pager_color_completion $__fanus_p[2]
set -g fish_pager_color_description $__fanus_p[4]
set -g fish_pager_color_progress $__fanus_p[7] --background=$__fanus_p[6]
set -g fish_pager_color_selected_background --background=$__fanus_p[6]
set -g fish_pager_color_selected_completion $__fanus_p[7]
set -g fish_pager_color_selected_description $__fanus_p[7]
set -g fish_pager_color_selected_prefix $__fanus_p[7] --bold

# Kısaltmalar yazılıp boşluğa basılınca açılır: ne çalıştığını görürsün.
abbr -a guncelle 'sudo pacman -Syu'
abbr -a kur 'sudo pacman -S'
abbr -a kaldir 'sudo pacman -Rns'
abbr -a ara 'pacman -Ss'
abbr -a gs 'git status'
abbr -a gd 'git diff'
abbr -a gl 'git log --oneline --graph -20'
abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'

# 30 saniyeden uzun süren komut bitince bildirim gönder (tam ekran programlar hariç).
function __fanus_bitti --on-event fish_postexec
    set -l durum $status
    test "$CMD_DURATION" -gt 30000; or return
    set -q WAYLAND_DISPLAY; and command -q notify-send; or return
    set -l ad (string split -m1 ' ' -- (string trim -- $argv[1]))[1]
    contains -- $ad vim nvim nano less man ssh top htop btop claude fish bash watch; and return
    set -l sure (math -s0 $CMD_DURATION / 1000)
    set -l baslik Bitti; set -l kotu "Hata verdi"
    test $__fanus_dil = en; and set baslik Done; and set kotu Failed
    test $durum -eq 0; or set baslik $kotu
    notify-send -a fish "$baslik: $ad" "$sure s" &>/dev/null
end
