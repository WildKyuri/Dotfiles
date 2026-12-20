function onew --description "Crear una nota de Obsidian eligiendo carpeta"
    set folder (
        begin
            echo "⌂ RAÍZ DEL VAULT"
            obsidian folders
        end | \
        fzf \
            --prompt="Carpeta > " \
            --layout=reverse \
            --border
    )

    if test -z "$folder"
        return
    end

    read -P "Nombre de la nota: " name

    set name (string trim -- "$name")

    if test -z "$name"
        echo "Nombre vacío. Cancelado."
        return 1
    end

    # Evita escribir accidentalmente una ruta aquí.
    if string match -q '*/*' -- "$name"
        echo "El nombre no debe contener '/'. Selecciona la carpeta con fzf."
        return 1
    end

    # Da igual si escribiste .md o no.
    set name (string replace -r '\.md$' '' -- "$name")

    if test "$folder" = "⌂ RAÍZ DEL VAULT"
        set path "$name.md"
    else
        set path "$folder/$name.md"
    end

    # Si ya existe, no lo sobrescribimos.
    if contains -- "$path" (obsidian files ext=md)
        echo "La nota ya existe: $path"
        obsidian open path="$path"
        return
    end

    obsidian create path="$path" open
end
