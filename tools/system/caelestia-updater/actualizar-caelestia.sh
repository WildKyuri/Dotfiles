#!/usr/bin/env bash

set -Eeuo pipefail

readonly PROGRAMA="${0##*/}"
readonly ESTADO_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/actualizador-caelestia"
readonly FECHA="$(date '+%Y%m%d-%H%M%S')"
readonly LOG="$ESTADO_DIR/$FECHA.log"

MODO="actualizar"
FORZAR=0
RECONSTRUIDO=0
ACTUALIZACION_ESTADO=0

declare -a PAQUETES_RECONSTRUIR=()

color() {
    if [[ -t 1 ]]; then
        printf '\033[%sm' "$1"
    fi
}

info() {
    printf '%s==>%s %s\n' "$(color '1;34')" "$(color 0)" "$*"
}

aviso() {
    printf '%sADVERTENCIA:%s %s\n' "$(color '1;33')" "$(color 0)" "$*" >&2
}

error() {
    printf '%sERROR:%s %s\n' "$(color '1;31')" "$(color 0)" "$*" >&2
}

uso() {
    cat <<EOF
Uso: $PROGRAMA [opción]

Sin opciones:
  Actualiza Arch y AUR con yay, detecta cambios de Qt/Sndio,
  recompila lo necesario y verifica Caelestia.

Opciones:
  --reparar     No actualiza; detecta y corrige incompatibilidades actuales.
  --comprobar   Solo diagnostica. No instala ni recompila nada.
  --forzar      Actualiza y recompila quickshell-git, libcava y caelestia-shell.
  -h, --help    Muestra esta ayuda.

Registro:
  $ESTADO_DIR/
EOF
}

registrar() {
    mkdir -p "$ESTADO_DIR"
    printf '\n[%s] %s\n' "$(date '+%F %T')" "$*" >>"$LOG"
}

ejecutar_con_log() {
    registrar "EJECUTANDO: $(printf '%q ' "$@")"

    set +e
    "$@" 2>&1 | tee -a "$LOG"
    local estado=${PIPESTATUS[0]}
    set -e

    registrar "CÓDIGO DE SALIDA: $estado"
    return "$estado"
}

exigir_comando() {
    if ! command -v "$1" >/dev/null 2>&1; then
        error "Falta el comando '$1'."
        exit 2
    fi
}

version_paquete() {
    pacman -Q "$1" 2>/dev/null | awk '{print $2}'
}

agregar_paquete() {
    local paquete=$1
    local existente

    for existente in "${PAQUETES_RECONSTRUIR[@]}"; do
        [[ "$existente" == "$paquete" ]] && return
    done

    PAQUETES_RECONSTRUIR+=("$paquete")
}

paquete_seleccionado() {
    local buscado=$1
    local paquete

    for paquete in "${PAQUETES_RECONSTRUIR[@]}"; do
        [[ "$paquete" == "$buscado" ]] && return 0
    done

    return 1
}

quickshell_compatible() {
    quickshell --private-check-compat
}

bibliotecas_faltantes() {
    local archivo
    local salida
    local -a archivos=(
        /usr/bin/quickshell
        /usr/lib/libcava.so.1
        /usr/lib/qt6/qml/Caelestia/Services/libcaelestia-servicesplugin.so
    )

    for archivo in "${archivos[@]}"; do
        [[ -e "$archivo" ]] || continue
        salida="$(ldd "$archivo" 2>&1 || true)"
        if grep -q 'not found' <<<"$salida"; then
            printf '%s:\n%s\n' "$archivo" "$salida"
            return 0
        fi
    done

    return 1
}

libcava_sndio_roto() {
    [[ -e /usr/lib/libcava.so.1 ]] || return 1
    ldd /usr/lib/libcava.so.1 2>&1 | grep -Eq 'libsndio[^ ]* => not found'
}

reconstruir() {
    local paquete=$1

    if ! pacman -Q "$paquete" >/dev/null 2>&1; then
        aviso "El paquete '$paquete' no está instalado; se omite."
        return
    fi

    info "Recompilando $paquete con una construcción limpia..."
    ejecutar_con_log yay -S --rebuild --cleanmenu --answerclean All "$paquete"
    RECONSTRUIDO=1
}

diagnostico() {
    local estado=0
    local faltantes

    info "Versiones instaladas:"
    {
        pacman -Q quickshell-git qt6-base qt6-declarative sndio libcava caelestia-shell 2>&1 ||
            true
    } | tee -a "$LOG"

    info "Compatibilidad de Quickshell:"
    if quickshell_compatible 2>&1 | tee -a "$LOG"; then
        printf 'Correcta.\n'
    else
        estado=1
    fi

    info "Dependencias dinámicas:"
    if faltantes="$(bibliotecas_faltantes)"; then
        printf '%s\n' "$faltantes" | tee -a "$LOG"
        estado=1
    else
        printf 'No se encontraron bibliotecas ausentes.\n' | tee -a "$LOG"
    fi

    return "$estado"
}

while (($#)); do
    case "$1" in
        --reparar)
            [[ "$MODO" == "actualizar" ]] || {
                error "Solo se permite un modo de ejecución."
                exit 2
            }
            MODO="reparar"
            ;;
        --comprobar)
            [[ "$MODO" == "actualizar" ]] || {
                error "Solo se permite un modo de ejecución."
                exit 2
            }
            MODO="comprobar"
            ;;
        --forzar)
            FORZAR=1
            ;;
        -h | --help)
            uso
            exit 0
            ;;
        *)
            error "Opción desconocida: $1"
            uso
            exit 2
            ;;
    esac
    shift
done

if ((EUID == 0)); then
    error "Ejecuta esta herramienta como usuario normal, sin sudo."
    exit 2
fi

for comando in yay pacman quickshell ldd awk grep tee pgrep; do
    exigir_comando "$comando"
done

mkdir -p "$ESTADO_DIR"
registrar "INICIO: modo=$MODO forzar=$FORZAR"

if [[ "$MODO" == "comprobar" ]]; then
    if diagnostico; then
        info "Caelestia y Quickshell son compatibles."
        info "Registro: $LOG"
        exit 0
    fi

    error "Se encontraron incompatibilidades."
    info "Corrígelas con: $PROGRAMA --reparar"
    info "Registro: $LOG"
    exit 1
fi

QT_ANTES="$(version_paquete qt6-base || true)"
SNDIO_ANTES="$(version_paquete sndio || true)"

if [[ "$MODO" == "actualizar" ]]; then
    info "Actualizando repositorios oficiales y paquetes AUR..."
    if ejecutar_con_log yay -Syu --devel; then
        ACTUALIZACION_ESTADO=0
    else
        ACTUALIZACION_ESTADO=$?
        aviso "La actualización devolvió código $ACTUALIZACION_ESTADO."
        aviso "Se intentará reparar la pila gráfica; revisa el registro por si hubo otro error."
    fi
fi

QT_DESPUES="$(version_paquete qt6-base || true)"
SNDIO_DESPUES="$(version_paquete sndio || true)"

if ((FORZAR)); then
    agregar_paquete quickshell-git
    agregar_paquete libcava
    agregar_paquete caelestia-shell
else
    if [[ "$QT_ANTES" != "$QT_DESPUES" ]] || ! quickshell_compatible >/dev/null 2>&1; then
        info "Se detectó una actualización de Qt o un Quickshell incompatible."
        agregar_paquete quickshell-git
        agregar_paquete caelestia-shell
    fi

    if [[ "$SNDIO_ANTES" != "$SNDIO_DESPUES" ]] || libcava_sndio_roto; then
        info "Se detectó una actualización de Sndio o un libcava incompatible."
        agregar_paquete libcava
        agregar_paquete caelestia-shell
    fi
fi

for paquete in quickshell-git libcava caelestia-shell; do
    if paquete_seleccionado "$paquete"; then
        reconstruir "$paquete"
    fi
done

info "Ejecutando verificación final..."
if ! diagnostico; then
    error "La verificación final falló. No se marcará la reparación como correcta."
    info "Registro: $LOG"
    exit 1
fi

if ((RECONSTRUIDO)) && command -v caelestia >/dev/null 2>&1 && pgrep -x qs >/dev/null 2>&1; then
    info "Reiniciando la shell de Caelestia..."
    ejecutar_con_log caelestia shell -r -d
fi

if ((ACTUALIZACION_ESTADO != 0)); then
    aviso "La compatibilidad quedó corregida, pero la actualización había devuelto un error."
    aviso "Revisa el registro antes de considerar completa la actualización: $LOG"
    exit "$ACTUALIZACION_ESTADO"
fi

info "Actualización y compatibilidad verificadas."
info "Registro: $LOG"
