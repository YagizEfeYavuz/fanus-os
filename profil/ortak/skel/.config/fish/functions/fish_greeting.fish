function fish_greeting --description 'Fanus karşılaması: fanus ve sistem bilgisi'
    command -q fastfetch; or return
    # Dar pencerede resim satırları böler.
    test "$COLUMNS" -ge 72; or return
    set -l kaynak $HOME/.config/fastfetch/fanus.txt
    set -l hazir $HOME/.cache/fanus/fanus-$__fanus_p[1]-$__fanus_p[3].txt
    if not test -s $hazir; or test $kaynak -nt $hazir
        # Su ve balık duvar kâğıdının renklerini alır; cam, kum ve göz sabittir.
        function __fanus_rgb
            set -l h (string match -r '(..)(..)(..)' -- $argv[1])[2..4]
            set -l k $argv[2]
            string join ';' (for x in $h; math -s0 "min(255, 0x$x * $k)"; end)
        end
        mkdir -p (path dirname $hazir)
        set -l t (string collect <$kaynak)
        set t (string replace -a @SU@ (__fanus_rgb $__fanus_p[1] 0.52) -- $t | string collect)
        set t (string replace -a @KOPUK@ (__fanus_rgb $__fanus_p[1] 1) -- $t | string collect)
        set t (string replace -a @BALIK@ (__fanus_rgb $__fanus_p[3] 1) -- $t | string collect)
        set t (string replace -a @KARIN@ (__fanus_rgb $__fanus_p[3] 0.78) -- $t | string collect)
        set t (string replace -a @CAM@ '202;210;222' -- $t | string collect)
        set t (string replace -a @ISIK@ '255;255;255' -- $t | string collect)
        set t (string replace -a @GOZ@ '28;24;34' -- $t | string collect)
        set t (string replace -a @KUM@ '214;184;140' -- $t | string collect)
        set t (string replace -a @YOSUN@ '104;176;126' -- $t | string collect)
        printf '%s\n' $t >$hazir
        functions -e __fanus_rgb
    end
    fastfetch -c $HOME/.config/fastfetch/fanus-$__fanus_dil.jsonc --logo-type file-raw --logo $hazir \
        --color-keys "#$__fanus_p[1]" --color-title "#$__fanus_p[3]" 2>/dev/null
    set -l ipucu 'Kısayollar: Süper + F1    Yardım: yardim'
    test $__fanus_dil = en; and set ipucu 'Shortcuts: Super + F1    Help: yardim'
    printf '\n  %s%s%s\n\n' (set_color $__fanus_p[4]) $ipucu (set_color normal)
end
