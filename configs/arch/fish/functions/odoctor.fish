function __od_sec
    echo
    echo "══ $argv ══"
end

# Ejecuta un comando midiendo tiempo, código de salida y salida (stdin = terminal, como en uso real).
function __od_run --argument-names label
    set -l o (mktemp)
    set -l t0 (date +%s%N)
    timeout 30 $argv[2..-1] >$o 2>$o.err
    set -l st $status
    set -l ms (math "floor(("(date +%s%N)" - $t0) / 1000000)")
    set -l bytes (stat -c %s $o)
    set -l tag OK
    test $st -ne 0; and set tag FALLA
    test $st -eq 0 -a $bytes -eq 0; and set tag "SIN-SALIDA"
    test $st -eq 124; and set tag TIMEOUT
    printf '%-34s [%s] exit=%s bytes=%s %sms\n' $label $tag $st $bytes $ms
    test -s $o; and head -c 400 $o | string replace -r '^' '      out| '
    test -s $o.err; and head -c 400 $o.err | string replace -r '^' '      err| '
    rm -f $o $o.err
end

function odoctor --description "Diagnóstico completo de las funciones o* y la CLI de Obsidian"
    __od_sec "1. Entorno"
    echo "fish:    "(fish --version)
    echo "SHELL:   "(set -q SHELL; and echo $SHELL; or echo '(vacío)')
    echo "sistema: "(string replace -rf '^PRETTY_NAME="?([^"]*)"?$' '$1' </etc/os-release | head -1)" / "(uname -r)
    for tool in fzf rg bat nvim python3 find pgrep timeout
        if command -q $tool
            echo (printf '%-8s' $tool)(command -v $tool)"  "(command $tool --version 2>&1 | head -1)
        else
            echo (printf '%-8s' $tool)"NO ENCONTRADO"
        end
    end

    __od_sec "2. Qué archivos carga fish (¿están los parches?)"
    for f in onote oedit osearch orecent omove orename odel orestore __ovault
        set -l d (functions --details $f 2>/dev/null)
        if test -z "$d"; or test "$d" = n/a; or test "$d" = -
            echo (printf '%-10s' $f)"NO DEFINIDA"
        else
            set -l usa_cli (test -f "$d"; and grep -c 'vault info=path' $d)
            set -l usa_ov (test -f "$d"; and grep -c '__ovault' $d)
            echo (printf '%-10s' $f)"$d  [vault info=path: $usa_cli, __ovault: $usa_ov]"
        end
    end

    __od_sec "3. Binario y proceso de Obsidian"
    type -a obsidian 2>&1 | head -4
    set -l bin (command -v obsidian)
    test -n "$bin"; and echo "real:    "(readlink -f $bin)
    echo "procesos: "(pgrep -fc 'obsidian')" (pgrep -f obsidian/app.asar → "(pgrep -fc 'obsidian/app.asar')")"
    __od_run "obsidian version" obsidian version

    __od_sec "4. vault info=path (el comando sospechoso) vs los que sí funcionan"
    __od_run "vault info=path" obsidian vault info=path
    __od_run "vault info=path | cat" sh -c 'obsidian vault info=path | cat'
    __od_run "vault info=name" obsidian vault info=name
    __od_run "vault (completo)" obsidian vault
    __od_run "folders (usa onew)" obsidian folders
    __od_run "files ext=md total" obsidian files ext=md total
    set -l cap (obsidian vault info=path)
    echo "capturado por fish (…): "(count $cap)" línea(s) → [$cap]"

    __od_sec "5. Resolución del vault sin CLI"
    for c in $XDG_CONFIG_HOME/obsidian/obsidian.json $HOME/.config/obsidian/obsidian.json $HOME/.var/app/md.obsidian.Obsidian/config/obsidian/obsidian.json
        test -f "$c"; and begin
            echo "obsidian.json: $c"
            python3 -I -c '
import json, sys
for k, v in json.load(open(sys.argv[-1])).get("vaults", {}).items():
    print("   ", k, v.get("path"), "(abierto)" if v.get("open") else "")' $c
        end
    end
    set -l v (__ovault)
    echo "__ovault → [$v]"
    if test -d "$v"
        test (realpath $v) != (string trim -r -c / -- $v); and echo "AVISO: el vault es un enlace simbólico → realpath: "(realpath $v)" (find no lo sigue sin barra final)"
        set -l n (find "$v" \( -path "$v/.trash" -o -path "$v/.obsidian" \) -prune -o -type f \( -name '*.md' -o -name '*.excalidraw' -o -name '*.canvas' -o -name '.*' \) -printf '%P\n' 2>/dev/null | count)
        echo "find (misma expresión de oedit) → $n archivos"
        set -l sample (find "$v" -name '*.md' -not -path '*/.*' -printf '%P\n' 2>/dev/null | head -1)
        if test -n "$sample"
            echo "nota de prueba: $sample"
            __od_run "obsidian read path=…" obsidian read path="$sample"
        end
    else
        echo "FALLA: no es un directorio válido"
    end

    __od_sec "6. Preview de fzf (se ejecuta con \$SHELL -c)"
    if test -n "$SHELL"
        set -l r ($SHELL -c 'if command -v bat >/dev/null 2>&1; then echo sintaxis-bash-ok; else echo sintaxis-bash-ok-sin-bat; fi' 2>&1 | head -2)
        echo "con $SHELL → $r"
    end
    echo
    echo "Fin. Pega todo este bloque."
end
