#!/usr/bin/env bash

set -Eeuo pipefail

readonly ORIGEN="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/actualizar-caelestia.sh"
readonly DESTINO="${HOME}/.local/bin/actualizar-caelestia"

if [[ ! -f "$ORIGEN" ]]; then
    printf 'ERROR: No existe %s\n' "$ORIGEN" >&2
    exit 1
fi

mkdir -p "$(dirname -- "$DESTINO")"

if [[ -e "$DESTINO" || -L "$DESTINO" ]]; then
    if [[ -L "$DESTINO" ]] && [[ "$(readlink -f -- "$DESTINO")" == "$(readlink -f -- "$ORIGEN")" ]]; then
        printf 'Ya está instalado: %s\n' "$DESTINO"
        exit 0
    fi

    printf 'Ya existe %s y no se sobrescribirá.\n' "$DESTINO" >&2
    exit 1
fi

ln -s "$ORIGEN" "$DESTINO"
printf 'Instalado: %s\n' "$DESTINO"
printf 'Ejecuta: actualizar-caelestia --help\n'
