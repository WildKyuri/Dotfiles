#!/usr/bin/env bash
# Instala el entorno PIC16 con los ejecutables en /opt/tools-pic.
# Uso: bash instalar.sh
set -euo pipefail

SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="/opt/tools-pic"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
NVIM="$CONF/nvim"
FISH_DIR="$CONF/fish/functions"
STAMP="$(date +%F-%H%M%S)"

say() { printf '==> %s\n' "$*"; }
die() { printf '[ERROR] %s\n' "$*" >&2; exit 1; }

backup() {
  local target="$1"
  if [[ -e "$target" ]]; then
    cp -a -- "$target" "$target.bak-$STAMP"
    say "Respaldo: $target.bak-$STAMP"
  fi
}

command -v gpasm >/dev/null 2>&1 || die "Falta gpasm. Instala gputils: sudo pacman -S gputils"
command -v fish >/dev/null 2>&1 || die "Falta Fish."
command -v nvim >/dev/null 2>&1 || die "Falta Neovim."

for f in opt/tools-pic/pic-asm opt/tools-pic/pic-asm-lsp \
         fish/functions/picas.fish \
         nvim/ftdetect/pic14asm.lua nvim/syntax/pic14asm.vim \
         nvim/indent/pic14asm.lua nvim/ftplugin/pic14asm.lua \
         nvim/conf-plugs/pic_asm.lua; do
  [[ -f "$SRC/$f" ]] || die "Falta $SRC/$f"
done

say "Instalando ejecutables en $DEST"
sudo install -d -m755 "$DEST"
sudo install -m755 "$SRC/opt/tools-pic/pic-asm" "$DEST/pic-asm"
sudo install -m755 "$SRC/opt/tools-pic/pic-asm-lsp" "$DEST/pic-asm-lsp"

say "Instalando función Fish"
backup "$FISH_DIR/picas.fish"
install -Dm644 "$SRC/fish/functions/picas.fish" "$FISH_DIR/picas.fish"

say "Instalando archivos de Neovim"
backup "$NVIM/ftdetect/pic14asm.lua"
backup "$NVIM/syntax/pic14asm.vim"
backup "$NVIM/indent/pic14asm.lua"
backup "$NVIM/ftplugin/pic14asm.lua"
backup "$NVIM/lua/config/conf-plugs/pic_asm.lua"

install -Dm644 "$SRC/nvim/ftdetect/pic14asm.lua" "$NVIM/ftdetect/pic14asm.lua"
install -Dm644 "$SRC/nvim/syntax/pic14asm.vim" "$NVIM/syntax/pic14asm.vim"
install -Dm644 "$SRC/nvim/indent/pic14asm.lua" "$NVIM/indent/pic14asm.lua"
install -Dm644 "$SRC/nvim/ftplugin/pic14asm.lua" "$NVIM/ftplugin/pic14asm.lua"
install -Dm644 "$SRC/nvim/conf-plugs/pic_asm.lua" "$NVIM/lua/config/conf-plugs/pic_asm.lua"

say "Creando enlaces en ~/.local/bin"
mkdir -p "$HOME/.local/bin"
ln -sfn "$DEST/pic-asm" "$HOME/.local/bin/pic-asm"
ln -sfn "$DEST/pic-asm-lsp" "$HOME/.local/bin/pic-asm-lsp"

say "Verificando"
"$DEST/pic-asm" --version
fish -n "$FISH_DIR/picas.fish"
nvim --headless +qa >/dev/null 2>&1 || die "Neovim no arranca; revisa la configuración."

cat <<'FIN'

Listo. Abre una terminal nueva (o ejecuta `exec fish`) y comprueba:

  picas --help
  pic-asm --devices | head
  nvim prueba.asm        # :set filetype? debe responder pic14asm

Si venías de ~/.local/share/pic-tools, puedes borrar esa copia:
  rm -f ~/.local/share/pic-tools/pic-asm ~/.local/share/pic-tools/pic-asm-lsp
FIN
