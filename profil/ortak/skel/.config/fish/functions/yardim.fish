function yardim --description 'Fanus OS terminal yardımı'
    set -l s \U000F4F03 \U000F4F08 \U000F4F05 \U000F4F0C
    set -l b Paketler Terminal Dosyalar Fanusshell
    set -l m 'guncelle|sistemi güncelle' 'kur <ad>|paket kur' 'kaldir <ad>|paketi ve artıklarını kaldır' 'ara <ad>|depolarda ara' - \
        'Tab|tamamla, listede gez' 'Sağ ok|soluk öneriyi kabul et' 'Yukarı ok|yazdığınla başlayan eski komutlar' 'Ctrl + R|geçmişte ara' - \
        'cikar <arşiv>|zip, tar, 7z, zst açar' 'yedekle <dosya>|tarihli kopya bırakır' '.. ve ...|bir ya da iki klasör yukarı' - \
        'fanusshell wallpaper <resim>|duvar kâğıdı ve renkler' 'fanusshell night toggle|gece ışığı' 'fanusshell shot region|bölge ekran görüntüsü'
    if test $__fanus_dil = en
        set b Packages Terminal Files Fanusshell
        set m 'guncelle|update the system' 'kur <name>|install a package' 'kaldir <name>|remove a package and its leftovers' 'ara <name>|search the repositories' - \
            'Tab|complete, then move through the list' 'Right arrow|accept the faint suggestion' 'Up arrow|earlier commands that start like this' 'Ctrl + R|search history' - \
            'cikar <archive>|opens zip, tar, 7z, zst' 'yedekle <file>|leaves a dated copy' '.. and ...|one or two folders up' - \
            'fanusshell wallpaper <image>|wallpaper and colours' 'fanusshell night toggle|night light' 'fanusshell shot region|screenshot of an area'
    end
    # Fanusshell komutları yalnızca onun çalıştığı Hyprland oturumunda işe yarar.
    if test -n "$XDG_CURRENT_DESKTOP"; and not string match -qi '*hyprland*' -- "$XDG_CURRENT_DESKTOP"
        set m $m[1..-5]
    end
    set -l i 1
    printf '\n  %s%s  %s%s\n' (set_color $__fanus_p[1] --bold) $s[1] $b[1] (set_color normal)
    for satir in $m
        if test "$satir" = -
            set i (math $i + 1)
            printf '\n  %s%s  %s%s\n' (set_color $__fanus_p[1] --bold) $s[$i] $b[$i] (set_color normal)
            continue
        end
        set -l p (string split '|' -- $satir)
        printf '     %s%s%s%s\n' (set_color $__fanus_p[3]) (string pad -r -w 31 -- $p[1]) (set_color $__fanus_p[2]) "$p[2]"(set_color normal)
    end
    echo
end
