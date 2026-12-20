function odel --description "Mover un archivo de Obsidian a .trash"
    set vault (__ovault)

    if test -z "$vault"
        echo "No pude determinar la ruta del vault."
        return 1
    end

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
            -printf '%P\n' 2>/dev/null |
        sort |
        env SHELL=/bin/bash fzf \
            --prompt="Eliminar > " \
            --layout=reverse \
            --border \
            --preview='obsidian read path={} 2>/dev/null' \
            --preview-window='right:60%:wrap'
    )

    if test -z "$file"
        return
    end

    echo
    echo "Archivo seleccionado:"
    echo "  $file"
    echo

    read -P "¿Mover a .trash? [y/N] " confirm

    switch (string lower -- "$confirm")
        case y yes s si sí
            obsidian delete path="$file"

            if test $status -eq 0
                echo
                echo "Movido a .trash:"
                echo "  $file"
            else
                echo
                echo "No se pudo eliminar el archivo."
                return 1
            end

        case '*'
            echo "Cancelado."
    end
end
