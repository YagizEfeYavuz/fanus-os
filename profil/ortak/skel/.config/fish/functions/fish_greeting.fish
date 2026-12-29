function fish_greeting --description 'Fanus karşılaması: fanus ve sistem bilgisi'
    command -q fastfetch; or return
    # Dar pencerede resim satırları böler.
    test "$COLUMNS" -ge 72; or return
    set -l kaynak $HOME/.config/fastfetch/fanus.txt
    set -l hazir $HOME/.cache/fanus/fanus-$__fanus_p[1]-$__fanus_p[3].txt
    if not test -s $hazir; or test $kaynak -nt $hazir
        # Su hep mavidir, manzaranın renginden biraz alır; cam, balık, kum ve göz sabittir.
        function __fanus_kar --argument-names renk r g b pay
            set -l h (string match -r '(..)(..)(..)' -- $renk)[2..4]
            string join ';' (math -s0 "0x$h[1] * $pay + $r * (1 - $pay)") (math -s0 "0x$h[2] * $pay + $g * (1 - $pay)") (math -s0 "0x$h[3] * $pay + $b * (1 - $pay)")
        end
        mkdir -p (path dirname $hazir)
        set -l t (string collect <$kaynak)
        set t (string replace -a @SU@ (__fanus_kar $__fanus_p[1] 34 112 150 0.18) -- $t | string collect)
        set t (string replace -a @KOPUK@ (__fanus_kar $__fanus_p[1] 120 196 214 0.3) -- $t | string collect)
        set t (string replace -a @BALIK@ '255;143;112' -- $t | string collect)
        set t (string replace -a @KARIN@ '255;196;164' -- $t | string collect)
        set t (string replace -a @CAM@ '202;210;222' -- $t | string collect)
        set t (string replace -a @ISIK@ '255;255;255' -- $t | string collect)
        set t (string replace -a @GOZ@ '28;24;34' -- $t | string collect)
        set t (string replace -a @KUM@ '214;184;140' -- $t | string collect)
        set t (string replace -a @YOSUN@ '104;176;126' -- $t | string collect)
        printf '%s\n' $t >$hazir
        functions -e __fanus_kar
    end
    fastfetch -c $HOME/.config/fastfetch/fanus-$__fanus_dil.jsonc --logo-type file-raw --logo $hazir \
        --color-keys "#$__fanus_p[1]" --color-title "#$__fanus_p[3]" 2>/dev/null
    set -l ipucu 'Kısayollar: Süper + F1    Yardım: yardim'
    test $__fanus_dil = en; and set ipucu 'Shortcuts: Super + F1    Help: yardim'
    printf '\n  %s%s%s\n\n' (set_color $__fanus_p[4]) $ipucu (set_color normal)
end
