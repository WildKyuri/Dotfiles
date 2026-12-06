#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$(realpath -- "$0")")"
root=$PWD
# Verificar integridad de los ejemplos
for n in Arduino ESP ATtiny; do
  for archivo in "$n.ino" sketch.yaml; do
    if [[ ! -f "$root/ejemplos/$n/$archivo" ]]; then
      echo "[ERROR] Falta el archivo ejemplos/$n/$archivo"
      exit 1
    fi
  done
done
[[ $EUID != 0 ]] || {
  echo 'Ejecuta sin sudo.'
  exit 1
}
ask() {
  local r
  read -rp "$1 [s/N] " r
  [[ $r =~ ^[sS]$ ]]
}
missing=()
for pair in bash:bash python:python3 arduino-cli:arduino-cli; do
  p=${pair%:*}
  c=${pair#*:}
  if command -v "$c" >/dev/null; then echo "[OK] $c"; else missing+=("$p"); fi
done
if ((${#missing[@]})); then
  echo "[!] Faltan: ${missing[*]}"
  ask '¿Instalar con pacman?' || exit 1
  sudo pacman -S --needed "${missing[@]}"
fi
cores=$(arduino-cli core list)
for core in arduino:avr esp32:esp32 esp8266:esp8266 diy_attiny:avr; do
  if awk -v c="$core" '$1==c {found=1} END {exit !found}' <<<"$cores"; then
    echo "[OK] $core"
    continue
  fi
  echo "[!] Falta $core"
  ask "¿Instalar $core?" || exit 1
  case $core in
  esp32:esp32) url=https://espressif.github.io/arduino-esp32/package_esp32_index.json ;;
  esp8266:esp8266) url=https://arduino.esp8266.com/stable/package_esp8266com_index.json ;;
  diy_attiny:avr) read -rp 'URL del índice de tu core diy_attiny (vacío para usar configuración existente): ' url ;;
  *) url= ;;
  esac
  if [[ -n $url ]]; then
    arduino-cli core update-index --additional-urls "$url"
    arduino-cli core install "$core" --additional-urls "$url"
  else
    arduino-cli core update-index
    arduino-cli core install "$core"
  fi
done
for fqbn in arduino:avr:uno esp32:esp32:esp32 esp32:esp32:esp32c3 esp8266:esp8266:nodemcuv2 diy_attiny:avr:attiny85_diy:clock=8MHz,boot=none; do
  arduino-cli board details --fqbn "$fqbn" >/dev/null || {
    echo "[ERROR] Perfil no disponible: $fqbn"
    exit 1
  }
done
for f in "$root"/opt/tools-arduino/*; do
  n=${f##*/}
  link=/usr/local/bin/$n
  if [[ -e $link || -L $link ]]; then [[ -L $link && $(readlink "$link") == /opt/tools-arduino/$n ]] || {
    echo "[ERROR] Conflicto: $link"
    exit 1
  }; fi
done
sudo install -d /opt/tools-arduino /usr/local/bin
for f in "$root"/opt/tools-arduino/*; do
  n=${f##*/}
  sudo install -m 755 "$f" "/opt/tools-arduino/$n"
  sudo ln -sfn "/opt/tools-arduino/$n" "/usr/local/bin/$n"
done
read -rp "Directorio de ejemplos [$HOME/Arduino/ejemplos-tools]: " dest
dest=${dest:-$HOME/Arduino/ejemplos-tools}
mkdir -p -- "$dest"
for n in Arduino ESP ATtiny; do
  mkdir -p -- "$dest/$n"

  for archivo in "$n.ino" sketch.yaml; do
    if [[ ! -e "$dest/$n/$archivo" ]]; then
      cp -- "$root/ejemplos/$n/$archivo" "$dest/$n/"
      echo "[OK] Copiado $n/$archivo"
    else
      echo "[!] Se conserva $dest/$n/$archivo"
    fi
  done
done
if ! id -nG | grep -qw uucp; then
  echo '[!] En Arch, los puertos suelen requerir el grupo uucp.'
  if getent group uucp >/dev/null && ask '¿Agregar tu usuario a uucp?'; then
    sudo usermod -aG uucp "$(id -un)"
    echo 'Cierra sesión y vuelve a entrar.'
  fi
fi
echo "[OK] Instalado. Ejemplos: $dest"
