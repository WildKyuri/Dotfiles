function orename --description "Renombrar un archivo del vault"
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
            --prompt="Renombrar > " \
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

    set filename (basename -- "$file")

    switch "$filename"
        case '*.excalidraw.md'
            set suffix '.excalidraw.md'
        case '*.excalidraw'
            set suffix '.excalidraw'
        case '*.canvas'
            set suffix '.canvas'
        case '*.md'
            set suffix '.md'
        case '*'
            set suffix ''
    end

    if test -n "$suffix"
        set current_name (
            string replace \
                --regex \
                '\.(?:excalidraw\.md|excalidraw|canvas|md)$' \
                '' \
                -- "$filename"
        )
    else
        set current_name "$filename"
    end

    echo
    echo "Actual:"
    echo "  $filename"
    echo

    read -P "Nuevo nombre (sin extensión): " newname
    set newname (string trim -- "$newname")

    if test -z "$newname"
        return
    end

    if string match -q '*/*' -- "$newname"
        echo "El nombre no puede contener '/'."
        return 1
    end

    # Si accidentalmente escribes la extensión, la quitamos.
    set newname (
        string replace \
            --regex \
            '\.(?:excalidraw\.md|excalidraw|canvas|md)$' \
            '' \
            -- "$newname"
    )

    set newfilename "$newname$suffix"

    set dir (dirname -- "$file")

    if test "$dir" = "."
        set target "$newfilename"
    else
        set target "$dir/$newfilename"
    end

    if test "$target" = "$file"
        echo "El nombre no cambió."
        return
    end

    if test -e "$vault/$target"
        echo
        echo "Ya existe:"
        echo "  $target"
        echo
        echo "No se renombró nada."
        return 1
    end

    if obsidian rename path="$file" name="$newfilename"
        echo
        echo "Renombrado:"
        echo "  $target"
    else
        echo "No se pudo renombrar."
        return 1
    end
end
