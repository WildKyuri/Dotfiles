# Centro PIC16 para Fish + fzf.
# Instalar como ~/.config/fish/functions/picas.fish
# Depende de: fzf, gputils (gpasm), simulide y /opt/tools-pic/pic-asm

function __p_herramientas
    set -l herramientas "/opt/tools-pic"
    if test -x "$herramientas/pic-asm"
        echo "$herramientas"
        return 0
    end
    echo '[ERROR] Falta /opt/tools-pic/pic-asm' >&2
    return 1
end

function __p_fzf --argument-names encabezado
    set -l extras $argv[2..-1]
    fzf --height=85% --layout=reverse --border=rounded --no-multi \
        --cycle --info=inline --prompt='PIC16 > ' \
        --header="$encabezado" $extras
end

function __p_pausa
    set -l descartado
    read --prompt-str 'Pulsa Enter para volver al menú... ' descartado </dev/tty
end

function __p_archivo --argument-names dir
    set -l archivos (find "$dir" -maxdepth 1 -type f -name '*.asm' 2>/dev/null | sort)
    set -l total (count $archivos)
    if test $total -eq 0
        echo '[!] No hay archivos .asm en este directorio.' >&2
        return 1
    end
    if test $total -eq 1
        printf '%s\n' $archivos[1]
        return 0
    end
    printf '%s\n' $archivos | __p_fzf 'Elige el archivo .asm · Enter: abrir · Esc: cancelar' \
        --delimiter=/ --with-nth=-1 \
        --preview='head -n 40 -- {}' --preview-window='right,55%,wrap' \
        --bind='ctrl-/:toggle-preview'
end

function __p_compilar --argument-names pic archivo
    set archivo (realpath -- "$archivo")
    set -l dir (dirname -- "$archivo")
    echo
    echo "==> $archivo"
    echo
    "$pic" "$archivo"
    set -l resultado $status
    if test $resultado -eq 0
        set -g __PIC_HEX (string replace -r '\.[^.]*$' '' -- "$archivo").hex
    end
    return $resultado
end

function __p_abrir_simulide --argument-names dir
    if not command -sq simulide
        echo '[!] No encuentro SimulIDE en PATH.' >&2
        return 1
    end
    set -l circuito (find "$dir" -maxdepth 1 -type f -name '*.sim1' 2>/dev/null | head -n1)
    if test -n "$circuito"
        echo "==> Abriendo SimulIDE con $circuito"
        simulide "$circuito" >/dev/null 2>&1 &
    else
        echo '==> Abriendo SimulIDE (sin circuito .sim1 en la carpeta)'
        simulide >/dev/null 2>&1 &
    end
    disown 2>/dev/null
end

function __p_ayuda --argument-names pic
    echo 'Uso: picas                      Menú interactivo'
    echo '     picas build [archivo.asm]  Compila y deja el .hex'
    echo '     picas check [archivo.asm]  Valida sin artefactos'
    echo '     picas clean [archivo.asm]  Borra .hex/.lst/.cod'
    echo '     picas devices              PIC16 que simula SimulIDE'
    echo '     picas gpasm-devices        PIC16 que soporta gpasm'
    echo
    "$pic" --help
end

function __p_menu --argument-names pic dir
    set -l archivo (__p_archivo "$dir")
    if test -z "$archivo"
        return 0
    end

    while true
        if not test -f "$archivo"
            echo "[!] Ya no existe el archivo: $archivo" >&2
            set archivo (__p_archivo "$dir")
            test -z "$archivo"; and return 0
        end

        set -l opciones \
            '00  Elegir otro archivo .asm' \
            '01  Compilar y generar .hex' \
            '02  Compilar y abrir SimulIDE' \
            '03  Validar sin artefactos (--check)' \
            '04  Limpiar artefactos' \
            '05  Ver PIC16 que simula SimulIDE' \
            '06  Ver PIC16 que soporta gpasm' \
            '07  Editar el .asm con Neovim' \
            '08  Ayuda y opciones de pic-asm' \
            '09  Salir'
        set -l opcion (printf '%s\n' $opciones | __p_fzf "Archivo: "(basename "$archivo")"  ·  Carpeta: $dir  ·  Enter: elegir")
        if test -z "$opcion"
            return 0
        end

        switch "$opcion"
            case '00*'
                set -l nuevo (__p_archivo "$dir")
                if test -n "$nuevo"
                    set archivo "$nuevo"
                end
            case '01*'
                __p_compilar "$pic" "$archivo"
                __p_pausa
            case '02*'
                __p_compilar "$pic" "$archivo"
                set -l resultado $status
                if test $resultado -eq 0
                    __p_abrir_simulide (dirname -- "$archivo")
                end
                __p_pausa
            case '03*'
                echo
                "$pic" --check "$archivo"
                __p_pausa
            case '04*'
                echo
                "$pic" --clean "$archivo"
                __p_pausa
            case '05*'
                echo
                "$pic" --devices
                __p_pausa
            case '06*'
                echo
                "$pic" --gpasm-devices
                __p_pausa
            case '07*'
                if command -sq nvim
                    nvim "$archivo"
                else
                    vi "$archivo"
                end
            case '08*'
                echo
                __p_ayuda "$pic"
                __p_pausa
            case '09*'
                return 0
        end
    end
end

function picas --description 'Centro PIC16: ensamblar .asm con gpasm y usar el .hex en SimulIDE'
    if not command -sq fzf
        echo '[ERROR] Falta fzf. Instala: sudo pacman -S --needed fzf' >&2
        return 1
    end
    if not command -sq gpasm
        echo '[ERROR] Falta gpasm. Instala: sudo pacman -S --needed gputils' >&2
        return 1
    end

    set -l herramientas (__p_herramientas)
    or return 1
    set -l pic "$herramientas/pic-asm"
    set -l dir (pwd -P)

    if test (count $argv) -gt 0
        switch $argv[1]
            case -h --help
                __p_ayuda "$pic"
                return 0
            case build compilar check validar clean limpiar
                set -l archivo $argv[2]
                if test -z "$archivo"
                    set archivo (__p_archivo "$dir")
                    or return 1
                end
                switch $argv[1]
                    case build compilar
                        __p_compilar "$pic" "$archivo"
                        return $status
                    case check validar
                        "$pic" --check "$archivo"
                        return $status
                    case clean limpiar
                        "$pic" --clean "$archivo"
                        return $status
                end
            case devices
                "$pic" --devices
                return $status
            case gpasm-devices
                "$pic" --gpasm-devices
                return $status
            case '*'
                echo "Uso: picas [build|check|clean|devices|gpasm-devices] [archivo.asm]" >&2
                return 2
        end
    end

    __p_menu "$pic" "$dir"
end
