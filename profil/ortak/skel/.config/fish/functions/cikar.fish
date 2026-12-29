function cikar --description 'Arşivi kendi adında bir klasöre açar'
    if test (count $argv) -ne 1; or not test -f "$argv[1]"
        echo 'cikar <arşiv>' >&2
        return 2
    end
    set -l tam (path resolve -- $argv[1])
    set -l ad (path basename -- $tam | string replace -r '\.(tar\.\w+|\w+)$' '')
    if test -e "$ad"
        echo "zaten var: $ad" >&2
        return 1
    end
    mkdir -- $ad; or return
    if not bsdtar -xf $tam -C $ad
        rmdir -- $ad 2>/dev/null
        return 1
    end
    echo "$ad/"
end
