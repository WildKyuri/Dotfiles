#!/usr/bin/env bash
set -euo pipefail
read -rp '¿Retirar las cinco herramientas? [s/N] ' r
[[ $r =~ ^[sS]$ ]] || exit 0
for n in arduino-upload arduino-monitor arduino-ports attiny-upload esp-upload; do
  link=/usr/local/bin/$n
  if [[ -L $link && $(readlink "$link") == /opt/tools-arduino/$n ]]; then sudo rm -- "$link"; fi
  sudo rm -f -- "/opt/tools-arduino/$n"
done
sudo rmdir /opt/tools-arduino 2>/dev/null || true
echo 'Se conservan cores, dependencias y sketches.'
