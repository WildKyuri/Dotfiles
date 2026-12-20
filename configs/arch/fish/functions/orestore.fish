function orestore --description "Restaurar archivos desde .trash de Obsidian"
    set vault (__ovault)

    if test -z "$vault"
        echo "No pude determinar la ruta del vault."
        return 1
    end

    set trash "$vault/.trash"

    if not test -d "$trash"
        echo "No existe .trash en este vault."
        return 1
    end

    # Elegir archivo eliminado
    set file (
        find "$trash" -type f \
            \( \
                -name '*.md' \
                -o -name '*.excalidraw' \
                -o -name '*.canvas' \
                -o -name '.*' \
            \) \
            -printf '%P\n' 2>/dev/null |
        sort |
        env SHELL=/bin/bash fzf \
            --prompt="Restaurar > " \
            --layout=reverse \
            --border \
            --preview='sed -n "1,200p" "'"$trash"'"/{} 2>/dev/null' \
            --preview-window='right:60%:wrap'
    )

    if test -z "$file"
        return
    end

    # Elegir carpeta destino
    set folder (
        begin
            echo "⌂ RAÍZ DEL VAULT"

            find "$vault" \
                \( \
                    -path "$vault/.trash" \
                    -o -path "$vault/.obsidian" \
                \) -prune \
                -o \
                -type d \
                -printf '%P\n' 2>/dev/null |
            string match -rv '^$'
        end |
        sort -u |
        env SHELL=/bin/bash fzf \
            --prompt="Restaurar en > " \
            --layout=reverse \
            --border
    )

    if test -z "$folder"
        return
    end

    set filename (basename -- "$file")

    if test "$folder" = "⌂ RAÍZ DEL VAULT"
        set relative_target "$filename"
    else
        set relative_target "$folder/$filename"
    end

    set source "$trash/$file"
    set target "$vault/$relative_target"

    # Nunca sobrescribir
    if test -e "$target"
        echo
        echo "Ya existe un archivo en:"
        echo "  $relative_target"
        echo
        echo "No se restauró nada."
        return 1
    end

    echo
    echo "Archivo:"
    echo "  $file"
    echo
    echo "Restaurar en:"
    echo "  $relative_target"
    echo

    read -P "¿Restaurar? [y/N] " confirm

    switch (string lower -- "$confirm")
        case y yes s si sí
            mv -- "$source" "$target"

            if test $status -ne 0
                echo "No se pudo restaurar el archivo."
                return 1
            end

            echo
            echo "Restaurado:"
            echo "  $relative_target"

            obsidian open path="$relative_target"

        case '*'
            echo "Cancelado."
    end
end
