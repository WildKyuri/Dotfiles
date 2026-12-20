function osearch --description "Buscar texto dentro del vault y abrir la coincidencia en Neovim"
    set vault (__ovault)

    if test -z "$vault"
        echo "No pude determinar la ruta del vault."
        return 1
    end

    if not type -q rg
        echo "Falta ripgrep."
        echo "Instálalo con: sudo pacman -S ripgrep"
        return 1
    end

    read -P "Buscar en el vault: " query
    set query (string trim -- "$query")

    if test -z "$query"
        return
    end

    set -lx OBSIDIAN_VAULT_PATH "$vault"

    set result (
        rg \
            --hidden \
            --line-number \
            --column \
            --no-heading \
            --color=never \
            --glob '!.obsidian/**' \
            --glob '!.trash/**' \
            --glob '*.md' \
            --glob '*.excalidraw' \
            --glob '*.canvas' \
            -- "$query" "$vault" 2>/dev/null |
        string replace -a "$vault/" "" |
        env SHELL=/bin/bash fzf \
            --prompt="Coincidencias > " \
            --layout=reverse \
            --border \
            --preview='
                entry={}
                if [[ "$entry" =~ ^(.*\.(md|excalidraw|canvas)):([0-9]+):([0-9]+):(.*)$ ]]; then
                    file="${BASH_REMATCH[1]}"
                    line="${BASH_REMATCH[3]}"

                    start=$((line - 8))
                    (( start < 1 )) && start=1
                    end=$((line + 12))

                    if command -v bat >/dev/null 2>&1; then
                        bat \
                            --style=numbers \
                            --color=always \
                            --highlight-line "$line" \
                            --line-range "$start:$end" \
                            -- "$OBSIDIAN_VAULT_PATH/$file"
                    else
                        sed -n "${start},${end}p" \
                            "$OBSIDIAN_VAULT_PATH/$file"
                    fi
                fi
            ' \
            --preview-window='right:60%:wrap'
    )

    if test -z "$result"
        return
    end

    set parsed (
        string match \
            --regex \
            --groups-only \
            '^(.*\.(?:md|excalidraw|canvas)):([0-9]+):([0-9]+):(.*)$' \
            -- "$result"
    )

    if test (count $parsed) -lt 3
        echo "No pude interpretar la coincidencia."
        return 1
    end

    set file "$parsed[1]"
    set line "$parsed[2]"
    set column "$parsed[3]"

    nvim "+call cursor($line, $column)" "$vault/$file"
end
