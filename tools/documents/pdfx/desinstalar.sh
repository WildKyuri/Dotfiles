#!/usr/bin/env bash
set -euo pipefail
read -r -p '¿Desinstalar PDFX? [s/N] ' answer
[[ $answer =~ ^[sS]$ ]] || exit 0
if [[ -L /usr/local/bin/pdfx && $(readlink /usr/local/bin/pdfx) == /opt/pdfx/pdfx ]]; then sudo rm -- /usr/local/bin/pdfx; fi
sudo rm -f -- /opt/pdfx/pdfx /opt/pdfx/modules/{common,help,convert,merge,extract,split,info}.sh
sudo rmdir /opt/pdfx/modules /opt/pdfx 2>/dev/null || true
echo '[+] PDFX desinstalado. Dependencias conservadas.'
