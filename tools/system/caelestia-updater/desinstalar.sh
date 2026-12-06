#!/usr/bin/env bash

set -Eeuo pipefail

readonly ORIGEN="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/actualizar-caelestia.sh"
readonly DESTINO="${HOME}/.local/bin/actualizar-caelestia"

if [[ ! -L "$DESTINO" ]] || [[ "$(readlink -f -- "$DESTINO")" != "$(readlink -f -- "$ORIGEN")" ]]; then
    printf 'No se encontró un enlace de esta herramienta en %s\n' "$DESTINO"
    exit 0
fi

read -r -p "¿Eliminar el comando $DESTINO? [s/N] " RESPUESTA
if [[ ! "$RESPUESTA" =~ ^[sS]$ ]]; then
    printf 'Operación cancelada.\n'
    exit 0
fi

rm -- "$DESTINO"
printf 'Comando eliminado. El proyecto y sus registros se conservaron.\n'
