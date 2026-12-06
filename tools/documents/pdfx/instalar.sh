#!/usr/bin/env bash
set -euo pipefail
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
[[ $EUID != 0 ]] || { echo 'Ejecuta como usuario normal, sin sudo.'; exit 1; }
command -v sudo >/dev/null || { echo 'Se requiere sudo.'; exit 1; }
missing=()
command -v img2pdf >/dev/null || missing+=(img2pdf)
command -v pdfinfo >/dev/null || missing+=(poppler)
command -v qpdf >/dev/null || missing+=(qpdf)
if ((${#missing[@]})); then
 printf '[!] Dependencias faltantes: %s\n' "${missing[*]}"
 read -r -p '¿Deseas instalarlas? [s/N] ' answer
 [[ $answer =~ ^[sS]$ ]] || exit 1
 command -v pacman >/dev/null || { echo 'Instala las dependencias manualmente (instalador automático para Arch).'; exit 1; }
 sudo pacman -S --needed "${missing[@]}"
fi
for cmd in img2pdf pdfinfo qpdf; do command -v "$cmd" >/dev/null || { echo "Falta $cmd"; exit 1; }; done
if [[ -e /usr/local/bin/pdfx || -L /usr/local/bin/pdfx ]]; then
 [[ -L /usr/local/bin/pdfx && $(readlink /usr/local/bin/pdfx) == /opt/pdfx/pdfx ]] || { echo 'Ya existe otro /usr/local/bin/pdfx. No se reemplazará.'; exit 1; }
fi
sudo install -d -m 755 /opt/pdfx/modules /usr/local/bin
sudo install -m 755 "$base/opt/pdfx/pdfx" /opt/pdfx/pdfx
for f in "$base"/opt/pdfx/modules/*.sh; do sudo install -m 644 "$f" /opt/pdfx/modules/; done
sudo ln -sfn /opt/pdfx/pdfx /usr/local/bin/pdfx
printf '[+] PDFX instalado. Ejecuta pdfx -h\n'
