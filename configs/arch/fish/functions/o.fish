function o --description "Panel de control del vault de Obsidian (el menú se repite hasta elegir Salir)"
    set -l opciones \
        "Abrir en Obsidian" \
        "Editar con Neovim" \
        "Buscar dentro del contenido" \
        "Nueva nota" \
        "Archivos recientes" \
        "Archivos recientes en Neovim" \
        "Exportar nota activa a PDF" \
        Renombrar \
        Mover \
        Eliminar \
        Restaurar \
        Salir

    while true
        # --height=~N dibuja el menú en línea: lo que imprimió la acción anterior
        # (p. ej. "Movido correctamente") se queda visible justo encima.
        set -l action (
            printf '%s\n' $opciones |
            fzf \
                --prompt="Obsidian > " \
                --layout=reverse \
                --border \
                --height='~20' \
                --header="Esc no sale · elige «Salir» para terminar"
        )
        set -l st $status

        # fzf devuelve 1 (sin coincidencia) o 130 (Esc / Ctrl-C): se ignora y se vuelve a mostrar.
        # Cualquier otro código es un fallo real de fzf; salimos para no quedar en un bucle infinito.
        if test -z "$action"
            if contains -- $st 0 1 130
                continue
            end
            echo "o: fzf falló (código $st)." >&2
            return $st
        end

        switch "$action"
            case "Abrir en Obsidian"
                onote

            case "Editar con Neovim"
                oedit

            case "Buscar dentro del contenido"
                osearch

            case "Nueva nota"
                onew

            case "Archivos recientes"
                orecent

            case "Archivos recientes en Neovim"
                orecent -e

            case "Exportar nota activa a PDF"
                oexport

            case Renombrar
                orename

            case Mover
                omove

            case Eliminar
                odel

            case Restaurar
                orestore

            case Salir
                return 0
        end
    end
end
