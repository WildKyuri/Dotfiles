function onote --description "Buscar y abrir archivos de Obsidian"
    # Ruta absoluta del vault activo
    set -lx OBSIDIAN_VAULT_PATH (__ovault)

    if test -z "$OBSIDIAN_VAULT_PATH"
        echo "No pude determinar la ruta del vault."
        return 1
    end

    set note (
        find "$OBSIDIAN_VAULT_PATH" -type f \
            \( \
                -name '*.md' \
                -o -name '*.excalidraw' \
                -o -name '*.canvas' \
                -o -name '.*' \
            \) \
            -printf '%P\n' 2>/dev/null |
        sort |
        env SHELL=/bin/bash fzf \
            --prompt="Obsidian > " \
            --layout=reverse \
            --border \
            --preview='
                obsidian read path={} 2>/dev/null ||
                sed -n "1,200p" "$OBSIDIAN_VAULT_PATH/{}" 2>/dev/null
            ' \
            --preview-window='right:60%:wrap'
    )

    if test -z "$note"
        return
    end

    obsidian open path="$note"
end
