function yedekle --description 'Dosyanın yanına tarihli kopya bırakır'
    if test (count $argv) -eq 0
        echo 'yedekle <dosya>...' >&2
        return 2
    end
    for f in $argv
        set -l h (string trim -r -c / -- $f).yedek-(date +%Y%m%d-%H%M%S)
        cp -a --update=none-fail -- $f $h; and echo $h; or return 1
    end
end
