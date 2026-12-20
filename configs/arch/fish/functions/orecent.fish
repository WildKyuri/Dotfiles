function orecent --description "Abrir archivos recientes del vault"
    set vault (__ovault)

    if test -z "$vault"
        echo "No pude determinar la ruta del vault."
        return 1
    end

    set mode obsidian

    switch "$argv[1]"
        case -e --edit
            set mode nvim
    end

    set -lx OBSIDIAN_VAULT_PATH "$vault"

    set file (
        find "$vault" \
            \( \
                -path "$vault/.trash" \
                -o -path "$vault/.obsidian" \
            \) -prune \
            -o \
            -type f \
            \( \
                -name '*.md' \
                -o -name '*.excalidraw' \
                -o -name '*.canvas' \
                -o -name '.*' \
            \) \
            -printf '%T@|%P\n' 2>/dev/null |
        sort -t '|' -k1,1nr |
        cut -d'|' -f2- |
        env SHELL=/bin/bash fzf \
            --prompt="Recientes > " \
            --layout=reverse \
            --border \
            --preview='
                if command -v bat >/dev/null 2>&1; then
                    bat --style=numbers --color=always -- "$OBSIDIAN_VAULT_PATH"/{}
                else
                    sed -n "1,200p" -- "$OBSIDIAN_VAULT_PATH"/{}
                fi
            ' \
            --preview-window='right:60%:wrap'
    )

    if test -z "$file"
        return
    end

    if test "$mode" = nvim
        nvim "$vault/$file"
    else
        obsidian open path="$file"
    end
end
