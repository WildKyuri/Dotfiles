function omove --description "Mover un archivo dentro del vault"
    set vault (__ovault)

    if test -z "$vault"
        echo "No pude determinar la ruta del vault."
        return 1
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
            -printf '%P\n' 2>/dev/null |
        sort |
        env SHELL=/bin/bash fzf \
            --prompt="Mover > " \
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
            string match --regex --invert '^$'
        end |
        sort -u |
        env SHELL=/bin/bash fzf \
            --prompt="Mover a > " \
            --layout=reverse \
            --border
    )

    if test -z "$folder"
        return
    end

    set filename (basename -- "$file")
    set source_dir (dirname -- "$file")

    if test "$source_dir" = "."
        set source_dir ""
    end

    if test "$folder" = "⌂ RAÍZ DEL VAULT"
        set destination_dir ""
        set target "$filename"
    else
        set destination_dir "$folder"
        set target "$folder/$filename"
    end

    if test "$source_dir" = "$destination_dir"
        echo "El archivo ya está en esa carpeta."
        return
    end

    if test -e "$vault/$target"
        echo
        echo "Ya existe:"
        echo "  $target"
        echo
        echo "No se movió nada."
        return 1
    end

    echo
    echo "Mover:"
    echo "  $file"
    echo
    echo "A:"
    echo "  $target"
    echo

    if obsidian move path="$file" to="$target"
        echo
        echo "Movido correctamente."
    else
        echo "No se pudo mover el archivo."
        return 1
    end
end
