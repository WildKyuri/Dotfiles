# Centro Arduino para Fish + fzf
# Instalar como ~/.config/fish/functions/ardu.fish
# Depende de: fzf, arduino-cli, python3 y los scripts de /opt/tools-arduino.

function __a_fzf --argument-names encabezado
    fzf --height=85% --layout=reverse --border=rounded --no-multi \
        --cycle --info=inline --prompt='Arduino > ' \
        --header="$encabezado"
end

function __a_pausa
    set -l descartado
    read --prompt-str 'Pulsa Enter para volver al menú... ' descartado </dev/tty
end

function __a_puertos_detectados
    # Se ignoran los ttyS internos del PC: suelen no ser placas conectadas.
    # La lista es orientativa: un puerto puede tener varios perfiles/FQBN.
    arduino-cli board list --format json 2>/dev/null | python3 -c '
import json, sys
try:
    value = json.load(sys.stdin)
except (ValueError, OSError):
    sys.exit(0)
if isinstance(value, dict):
    entries = value.get("detected_ports", value.get("ports", [])) or []
elif isinstance(value, list):
    entries = value
else:
    entries = []
seen = set()
for entry in entries:
    if not isinstance(entry, dict):
        continue
    port = entry.get("port", entry)
    if isinstance(port, str):
        address = port
    elif isinstance(port, dict):
        address = port.get("address", "")
    else:
        address = ""
    if not address or address in seen or address.startswith("/dev/ttyS"):
        continue
    seen.add(address)
    boards = entry.get("matching_boards") or []
    if isinstance(boards, dict):
        boards = [boards]
    names = [b.get("name", "?") for b in boards if isinstance(b, dict)]
    label = ", ".join(dict.fromkeys(names)) if names else "Placa no identificada"
    print(f"{address}  |  {label}")
'
end

function __a_seleccionar_puerto
    set -l entrada_manual '[+] Escribir el puerto manualmente'
    set -l filas (__a_puertos_detectados)
    set -l opciones $filas "$entrada_manual"
    set -l seleccion (printf '%s\n' $opciones | __a_fzf 'Selecciona el puerto  ·  Esc: cancelar  ·  /dev/ttyS* se omite por claridad')
    if test -z "$seleccion"
        return 1
    end

    set -l puerto
    if test "$seleccion" = "$entrada_manual"
        read --prompt-str 'Puerto (ej. /dev/ttyACM1): ' puerto </dev/tty
        or return 1
        set puerto (string trim -- "$puerto")
        if string match -rq '^tty(ACM|USB|S)[0-9]+$' -- "$puerto"
            set puerto "/dev/$puerto"
        end
    else
        set puerto (string replace -r '  \|  .*' '' -- "$seleccion")
    end

    if test -z "$puerto"
        echo '[!] No se indicó ningún puerto.' >&2
        return 1
    end
    if not test -e "$puerto"
        echo "[!] El puerto no existe ahora: $puerto" >&2
        __a_pausa >&2
        return 1
    end
    printf '%s\n' "$puerto"
end

function __a_seleccionar_baudios
    set -l manual '[+] Escribir otra velocidad'
    set -l opcion (printf '%s\n' \
        '9600' '115200' '57600' '74880' '19200' '38400' '230400' '4800' "$manual" \
        | __a_fzf 'Velocidad del monitor serie (debe coincidir con Serial.begin)')
    if test -z "$opcion"
        return 1
    end
    if test "$opcion" = "$manual"
        read --prompt-str 'Velocidad en baudios: ' opcion </dev/tty
        or return 1
        set opcion (string trim -- "$opcion")
    end
    if not string match -rq '^[0-9]+$' -- "$opcion"
        echo '[!] La velocidad debe ser un número entero positivo.' >&2
        return 1
    end
    if test "$opcion" -le 0
        echo '[!] La velocidad debe ser mayor que cero.' >&2
        return 1
    end
    printf '%s\n' "$opcion"
end

function __a_subir --argument-names proyecto script modelo
    if not test -x "$script"
        echo "[ERROR] Falta el script: $script" >&2
        __a_pausa
        return 1
    end
    set -l puerto (__a_seleccionar_puerto)
    if test -z "$puerto"
        return 1
    end

    echo
    echo "==> Proyecto: $proyecto"
    echo "==> Puerto:   $puerto"
    if test -n "$modelo"
        echo "==> Modelo:   $modelo"
    end
    echo
    pushd "$proyecto" >/dev/null
    if test -n "$modelo"
        "$script" "$modelo" -p "$puerto"
    else
        "$script" -p "$puerto"
    end
    set -l resultado $status
    popd >/dev/null

    echo
    if test $resultado -eq 0
        set_color green
        echo 'Carga finalizada.'
    else
        set_color red
        echo "La carga terminó con error (código $resultado)."
    end
    set_color normal
    __a_pausa
end

function __a_monitor
    set -l script /opt/tools-arduino/arduino-monitor
    if not test -x "$script"
        echo "[ERROR] Falta el script: $script" >&2
        __a_pausa
        return 1
    end

    set -l puerto (__a_seleccionar_puerto)
    if test -z "$puerto"
        return 1
    end
    set -l baudios (__a_seleccionar_baudios)
    if test -z "$baudios"
        return 1
    end

    set -l modo (printf '%s\n' \
        '01  Normal (mostrar todas las lecturas)' \
        '02  Solo cambios generales (todos los campos, sin tolerancia)' \
        '03  Campos específicos (escribir nombres manualmente)' \
        '04  Solo cambios con tolerancia personalizada' \
        | __a_fzf 'Modo del monitor serie · Esc: cancelar')
    if test -z "$modo"
        return 1
    end

    set -l extras
    switch "$modo"
        case '02*'
            # Detecta todos los campos y cada cambio, sin configuración.
            set extras --changes --delta 0
        case '03*'
            set -l campos
            read --prompt-str 'Nombres de campos separados por coma (ej. IR,Estado): ' campos </dev/tty
            or return 1
            set campos (string trim -- "$campos")
            if test -z "$campos"
                echo '[!] No elegiste ningún campo.'
                __a_pausa
                return 1
            end
            # Solo los nombres indicados: se comparan todos sus valores sin tolerancia.
            set extras --changes --delta 0 --watch "$campos"
        case '04*'
            set -l tolerancia
            read --prompt-str 'Cambio mínimo para campos numéricos con decimales/unidad (ej. 3): ' tolerancia </dev/tty
            or return 1
            set tolerancia (string trim -- "$tolerancia")
            if not string match -rq '^[0-9]+([.][0-9]+)?$' -- "$tolerancia"
                echo '[!] Escribe un número positivo o cero, usando punto decimal.'
                __a_pausa
                return 1
            end
            set extras --changes --delta "$tolerancia"
    end

    echo
    echo "==> Monitor: $puerto @ $baudios baudios"
    echo '==> Ctrl+C para cerrar el monitor y volver al menú.'
    echo
    "$script" -p "$puerto" -b "$baudios" $extras
    set -l resultado $status
    echo
    if test $resultado -ne 0
        echo "[!] El monitor terminó con código $resultado."
    end
    __a_pausa
end

function __a_editor --argument-names archivo
    if command -sq nvim
        nvim "$archivo"
    else if set -q EDITOR; and test -n "$EDITOR"; and command -sq "$EDITOR"
        "$EDITOR" "$archivo"
    else
        vi "$archivo"
    end
end

function __a_editar_proyecto --argument-names proyecto
    set -l archivos (find "$proyecto" -maxdepth 2 -type f | string match -r '.*\.(ino|h|hpp|c|cpp|yaml|yml)$')
    if test (count $archivos) -eq 0
        echo '[!] No encontré archivos .ino, .h, .cpp o .yaml en el proyecto.'
        __a_pausa
        return 1
    end
    set -l archivo (printf '%s\n' $archivos | __a_fzf 'Selecciona un archivo para editar con Neovim  ·  Esc: volver')
    if test -z "$archivo"
        return 1
    end
    __a_editor "$archivo"
end

function __a_editar_script
    set -l archivo (printf '%s\n' \
        'arduino-upload' 'attiny-upload' 'esp-upload' 'arduino-ports' 'arduino-monitor' \
        | __a_fzf 'Selecciona el script de /opt/tools-arduino/ que deseas editar')
    if test -z "$archivo"
        return 1
    end
    set -l destino "/opt/tools-arduino/$archivo"
    if not test -f "$destino"
        echo "[ERROR] No existe $destino"
        __a_pausa
        return 1
    end
    # sudoedit edita mediante una copia temporal, sin ejecutar Neovim como root.
    if test -w "$destino"
        __a_editor "$destino"
    else if command -sq nvim
        env SUDO_EDITOR=nvim sudoedit "$destino"
    else
        sudoedit "$destino"
    end
end

function __a_cambiar_proyecto --argument-names actual
    set -l ruta
    read --prompt-str "Directorio del proyecto [$actual]: " ruta </dev/tty
    or return 1
    set ruta (string trim -- "$ruta")
    if test -z "$ruta"
        printf '%s\n' "$actual"
        return 0
    end
    set ruta (string replace -r '^~(?=/|$)' "$HOME" -- "$ruta")
    if not string match -q '/*' -- "$ruta"
        set ruta "$actual/$ruta"
    end
    if not test -d "$ruta"
        echo "[ERROR] No existe el directorio: $ruta" >&2
        return 1
    end
    realpath -- "$ruta"
end

function ardu --description 'Centro Arduino: cargas, puertos, serial y edición con fzf'
    if not command -sq fzf
        echo '[ERROR] Falta fzf. Instala: sudo pacman -S --needed fzf' >&2
        return 1
    end
    if not command -sq arduino-cli
        echo '[ERROR] Falta arduino-cli. Instala: sudo pacman -S --needed arduino-cli' >&2
        return 1
    end
    if not command -sq python3
        echo '[ERROR] Falta python3. Instala: sudo pacman -S --needed python' >&2
        return 1
    end

    set -l proyecto (pwd -P)
    if test (count $argv) -gt 0
        if test "$argv[1]" = '--help'; or test "$argv[1]" = '-h'
            echo 'Uso: ardu [directorio-del-proyecto]'
            echo 'Menú de Arduino, ATtiny, ESP, puertos, monitor y editor.'
            return 0
        end
        if test -d "$argv[1]"
            set proyecto (realpath -- "$argv[1]")
        else
            echo "[ERROR] No existe el directorio: $argv[1]" >&2
            return 1
        end
    end

    while true
        set -l opciones \
            '01  Subir programa a Arduino UNO' \
            '02  Programar ATtiny85 (Arduino as ISP)' \
            '03  Subir programa a ESP32' \
            '04  Subir programa a ESP8266 NodeMCU' \
            '05  Subir programa a ESP32-C3' \
            '06  Monitor serie (puerto y baudios)' \
            '07  Ver placas y puertos' \
            '08  Editar sketch / archivos del proyecto' \
            '09  Cambiar directorio del proyecto' \
            '10  Editar scripts de /opt/tools-arduino' \
            '11  Ver núcleos instalados' \
            '12  Salir'
        set -l opcion (printf '%s\n' $opciones | __a_fzf "Proyecto: $proyecto  |  Escribe para filtrar · Enter: elegir · Esc: salir")
        if test -z "$opcion"
            return 0
        end
        switch "$opcion"
            case '01*'
                __a_subir "$proyecto" /opt/tools-arduino/arduino-upload
            case '02*'
                __a_subir "$proyecto" /opt/tools-arduino/attiny-upload
            case '03*'
                __a_subir "$proyecto" /opt/tools-arduino/esp-upload esp32
            case '04*'
                __a_subir "$proyecto" /opt/tools-arduino/esp-upload 8266
            case '05*'
                __a_subir "$proyecto" /opt/tools-arduino/esp-upload c3
            case '06*'
                __a_monitor
            case '07*'
                echo
                if test -x /opt/tools-arduino/arduino-ports
                    /opt/tools-arduino/arduino-ports
                else
                    arduino-cli board list
                end
                echo
                __a_pausa
            case '08*'
                __a_editar_proyecto "$proyecto"
            case '09*'
                set -l nueva (__a_cambiar_proyecto "$proyecto")
                if test -n "$nueva"
                    set proyecto "$nueva"
                end
            case '10*'
                __a_editar_script
            case '11*'
                echo
                arduino-cli core list
                echo
                __a_pausa
            case '12*'
                return 0
        end
    end
end
