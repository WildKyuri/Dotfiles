function __ovault --description "Ruta absoluta del vault de Obsidian (sin depender de 'obsidian vault info=path')"
    # 1) Override manual: set -Ux OBSIDIAN_VAULT /ruta/al/vault
    if set -q OBSIDIAN_VAULT; and test -d "$OBSIDIAN_VAULT"
        realpath -- "$OBSIDIAN_VAULT"
        return 0
    end

    # 2) Registro de Obsidian: vault que contiene el cwd, o el que está abierto.
    #    No usa la CLI, así que no le afectan sus fallos de salida.
    set -l cfg
    for c in $XDG_CONFIG_HOME/obsidian/obsidian.json $HOME/.config/obsidian/obsidian.json \
        $HOME/.var/app/md.obsidian.Obsidian/config/obsidian/obsidian.json
        if test -f "$c"
            set cfg $c
            break
        end
    end

    if test -n "$cfg"; and command -q python3
        set -l found (python3 -I -c '
import json, os, sys
try:
    vaults = json.load(open(sys.argv[-1])).get("vaults", {})
except Exception:
    sys.exit(1)
cwd = os.path.realpath(os.getcwd())
paths = [(v.get("path"), bool(v.get("open"))) for v in vaults.values() if v.get("path")]
paths = [(p, o) for p, o in paths if os.path.isdir(p)]
for p, _ in paths:
    rp = os.path.realpath(p)
    if cwd == rp or cwd.startswith(rp + os.sep):
        print(p); sys.exit(0)
for p, o in paths:
    if o:
        print(p); sys.exit(0)
if len(paths) == 1:
    print(paths[0][0]); sys.exit(0)
sys.exit(1)
' $cfg 2>/dev/null)
        if test -n "$found[1]"
            realpath -- "$found[1]"
            return 0
        end
    end

    # 3) Último recurso: la CLI, tolerando ruido (toma la última línea que sea un directorio real).
    for line in (obsidian vault info=path </dev/null 2>/dev/null | string replace -ra '\e\[[0-9;]*[A-Za-z]' '' | string replace -r '^path\s+' '' | string trim)
        if string match -q '/*' -- $line; and test -d "$line"
            realpath -- "$line"
            return 0
        end
    end

    return 1
end
