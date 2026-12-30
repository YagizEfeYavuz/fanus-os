# Kişisel sürüm: CachyOS'taki alışkanlıklar. Kurulu olmayan araç sessizce atlanır.
status is-interactive; or exit
fish_add_path -g ~/.local/bin ~/.cargo/bin

if command -q eza
    alias ls 'eza --icons --group-directories-first'
    alias ll 'eza -la --icons --git --group-directories-first'
    alias la 'eza -a --icons --group-directories-first'
    alias lt 'eza -aT --icons --group-directories-first'
    alias tree 'eza --tree --icons'
end
if command -q bat
    alias cat 'bat --paging=never'
    set -gx MANROFFOPT -c
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end
command -q fzf; and fzf --fish | source
command -q zoxide; and zoxide init --cmd cd fish | source

# yazi: çıkınca gezilen klasörde kalır
function y --description 'yazi dosya yöneticisi'
    set -l tmp (mktemp -t yazi-cwd.XXXXXX)
    yazi $argv --cwd-file=$tmp
    set -l yer (command cat -- $tmp)
    test -n "$yer"; and test "$yer" != "$PWD"; and builtin cd -- $yer
    command rm -f -- $tmp
end
# thefuck açılışı yavaşlatmasın: ilk "fuck" yazışta yüklenir
if command -q thefuck
    function fuck --description 'Son komuttaki yazım hatasını düzeltir'
        functions -e fuck
        thefuck --alias | source
        fuck $argv
    end
end

abbr -a .... 'cd ../../..'
abbr -a untar 'tar -xvf'
abbr -a temizle 'sudo pacman -Rns (pacman -Qtdq)'
abbr -a hatalar 'journalctl -p 3 -xb'
alias wget 'wget -c'
alias psmem 'ps auxf | sort -nr -k 4 | head -10'
function backup --argument-names dosya --description 'Dosyanın yanına .bak kopyası bırakır'
    test -n "$dosya"; and command cp -a -- $dosya $dosya.bak
end

# !! son komutu, !$ son komutun son sözcüğünü yazar
function __kisisel_son_komut
    switch (commandline -t)
        case '!'
            commandline -t -- $history[1]
            commandline -f repaint
        case '*'
            commandline -i !
    end
end
function __kisisel_son_sozcuk
    switch (commandline -t)
        case '!'
            commandline -t ''
            commandline -f history-token-search-backward
        case '*'
            commandline -i '$'
    end
end
bind ! __kisisel_son_komut
bind '$' __kisisel_son_sozcuk

# Fıstık: ~/fistik klasörünü yedekten geri koyunca çalışır
if test -f ~/fistik/fistik.py
    function fistik --description 'Fıstık muhabbet kuşu: fistik ac | fistik kapat'
        switch "$argv[1]"
            case ac aç
                setsid -f python3 ~/fistik/fistik.py $argv[2..-1] &>/dev/null
                echo 'Fıstık açıldı'
            case kapat
                python3 ~/fistik/fistik.py --stop
            case '*'
                echo 'Kullanım: fistik ac | fistik kapat'
                return 1
        end
    end
end
