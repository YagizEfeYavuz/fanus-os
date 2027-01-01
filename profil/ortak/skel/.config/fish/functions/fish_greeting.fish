function fish_greeting --description 'Fanus karşılaması: fanus ve sistem bilgisi'
    command -q fastfetch; or return
    # Dar pencerede resim sığmaz: yalnızca bilgiler gösterilir, çok darsa hiçbiri.
    test "$COLUMNS" -ge 48; or return
    set -l kaynak $HOME/.config/fastfetch/fanus.txt
    set -l ayar $HOME/.config/fastfetch/fanus-$__fanus_dil.jsonc
    # Pencere yöneticilerinde onun adı, masaüstü ortamlarında ortamın adı yazar (Mutter değil GNOME).
    set -l tur wm; string match -qir 'gnome|kde|xfce|cinnamon|mate|lxqt|lxde|budgie|cosmic' -- "$XDG_CURRENT_DESKTOP$DESKTOP_SESSION"; and set tur de
    set -l hazirayar $HOME/.cache/fanus/fanus-$__fanus_dil-$tur-$__fanus_p[1]-$__fanus_p[4].jsonc
    set -l hazir $HOME/.cache/fanus/fanus-$__fanus_p[1]-$__fanus_p[3].txt
    set -l k (string match -r '(..)(..)(..)' -- $__fanus_p[1])[2..4]
    set -l koyu 0; test (math "0x$k[1] * 3 + 0x$k[2] * 6 + 0x$k[3]") -lt 1280; and set koyu 1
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
        set -l cam '202;210;222'; test $koyu = 1; and set cam '104;116;136'
        set t (string replace -a @CAM@ $cam -- $t | string collect)
        set t (string replace -a @ISIK@ '255;255;255' -- $t | string collect)
        set t (string replace -a @GOZ@ '28;24;34' -- $t | string collect)
        set t (string replace -a @KUM@ '214;184;140' -- $t | string collect)
        set t (string replace -a @YOSUN@ '104;176;126' -- $t | string collect)
        set t (string replace -a @DERIN@ (__fanus_kar $__fanus_p[1] 24 82 120 0.14) -- $t | string collect)
        set t (string replace -a @SERIT@ '255;241;230' -- $t | string collect)
        set t (string replace -a @SARI@ '250;204;92' -- $t | string collect)
        set t (string replace -a @YILDIZ@ '240;108;120' -- $t | string collect)
        printf '%s\n' $t >$hazir
        functions -e __fanus_kar
    end
    if not test -s $hazirayar; or test $ayar -nt $hazirayar
        # Her satırın kendi rengi var. Açık renk temada (ana renk koyuysa) koyu tonlar kullanılır.
        set -l adlar sistem cekirdek bilgisayar islemci grafik masaustu kabuk paket bellek disk acik pil
        set -l tonlar ff8f70 f5c86b 8ab8e8 7fd6b5 c7a6ee f2a0c2 dcc39a f0a765 a5d67f 74cfdc a9b0f0 d6dc74
        test $koyu = 1; and set tonlar b3401f 7d5a00 1f5f96 146b4d 6f42a5 a02f66 705a2c 93500a 3f6a1a 0b6674 484fa3 62650a
        set -l a (string collect <$ayar | string replace -a @soluk@ (__fanus_rgb $__fanus_p[4]) | string replace '"type": "wm"' '"type": "'$tur'"' | string collect)
        for i in (seq (count $adlar))
            set a (string replace -a @$adlar[$i]@ (__fanus_rgb $tonlar[$i]) -- $a | string collect)
        end
        mkdir -p (path dirname $hazirayar)
        printf '%s\n' $a >$hazirayar
    end
    set -l resim --logo-type file-raw --logo $hazir
    test "$COLUMNS" -ge 76; or set resim --logo none
    # Uzun satır alta taşarsa çizimi böler; taşan kısım yazılmaz.
    printf '\e[?7l'
    fastfetch -c $hazirayar $resim 2>/dev/null
    printf '\e[?7h'
    # Süper + F1 yalnızca Hyprland ve Niri'de kısayol listesini açar; diğerlerinde liste Fanus Merkez'dedir.
    set -l ipucu 'Kısayollar: fanus-merkez    Yardım: yardim'
    test $__fanus_dil = en; and set ipucu 'Shortcuts: fanus-merkez    Help: fanus'
    if string match -qir 'hyprland|niri' -- "$XDG_CURRENT_DESKTOP"
        set ipucu 'Kısayollar: Süper + F1    Yardım: yardim'
        test $__fanus_dil = en; and set ipucu 'Shortcuts: Super + F1    Help: fanus'
    end
    printf '\n  %s%s%s\n' (set_color $__fanus_p[4]) $ipucu (set_color normal)
end

function __fanus_rgb --argument-names renk --description 'ff8f70 -> 38;2;255;143;112'
    set -l h (string match -r '(..)(..)(..)' -- $renk)[2..4]
    string join ';' 38 2 (math "0x$h[1]") (math "0x$h[2]") (math "0x$h[3]")
end
