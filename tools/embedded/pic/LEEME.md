# PIC16 con herramientas en /opt — instalación

Esta carpeta contiene la versión **corregida** del entorno PIC16 para que los
ejecutables vivan en `/opt/tools-pic` y no en el home. Es la copia que hay que
llevar al escritorio (o instalar en esta máquina cuando quieras dejar de usar
`~/.local/share/pic-tools`).

> [!important] Todavía no cambia nada
> Esta carpeta es solo un paquete de instalación. La configuración activa de la
> máquina sigue apuntando a `~/.local/share/pic-tools` hasta que ejecutes
> `instalar.sh` o copies los archivos a mano.

La configuración de usuario (Fish y Neovim) **sigue viviendo en el home**: son
archivos de configuración, no programas. Solo los dos ejecutables van a `/opt`.

## Cambios de esta versión

### `picas`: cambiar de archivo sin salir del menú

- Nueva opción `00  Elegir otro archivo .asm` al inicio del menú. Se puede usar
  en cualquier momento y conserva el archivo actual si se cancela con Esc.
- El selector muestra solo el nombre del archivo, con vista previa de las
  primeras 40 líneas (`ctrl-/` muestra u oculta la vista previa).
- La lista se vuelve a leer en cada intento, así que aparecen los `.asm` creados
  mientras se trabajaba.
- Al volver de Neovim (opción `07`) el menú sigue abierto con el mismo archivo;
  para pasar a otro se usa la opción `00`, sin cerrar `picas`.
- Si el archivo elegido ya no existe, el menú pide seleccionar otro en lugar de
  fallar.

### Neovim: LSP también fuera de `picas`

La causa real era la detección del filetype, no `picas`: un `.asm` con
`PROCESSOR PIC16F877A` (sin `LIST P=` ni `#include`) o con solo mnemónicos PIC
quedaba como `asm` y el LSP nunca se adjuntaba, se abriera desde donde se abriera.

- `ftdetect/pic14asm.lua` revisa hasta 400 líneas y acepta:
  - `LIST P=...` con cualquier separación;
  - `PROCESSOR 16F877A` y `PROCESSOR PIC16F877A`;
  - `#include <p16f877a.inc>`, `#include "p16f877a.inc"` e `include p16f84a.inc`;
  - `__CONFIG`, `__IDLOCS`, bloques `CBLOCK`/`ENDC`;
  - al menos dos mnemónicos o registros exclusivos de PIC (`movwf`, `btfsc`,
    `banksel`, `trisa`, `pclath`, etc.).
- Un `.asm` sin señales PIC (por ejemplo x86) sigue quedando como `asm`.
- `conf-plugs/pic_asm.lua` registra el cliente con la API nativa y deja que
  `vim.lsp.enable()` lo adjunte con `nvim archivo.asm`, `:e archivo.asm`, `:sp`,
  etc., sin importar el directorio ni si se abrió desde `picas`.
- Comando nuevo `:PicAsmLsp` para archivos que la detección no reconozca (por
  ejemplo un `.asm` nuevo y vacío): fuerza `filetype=pic14asm` y arranca el
  cliente.

## Qué hay aquí

```
tools/embedded/pic/
├── LEEME.md
├── instalar.sh
├── opt/tools-pic/
│   ├── pic-asm                 → /opt/tools-pic/pic-asm
│   └── pic-asm-lsp             → /opt/tools-pic/pic-asm-lsp
├── fish/functions/
│   └── picas.fish              → ~/.config/fish/functions/picas.fish
└── nvim/
    ├── ftdetect/pic14asm.lua   → ~/.config/nvim/ftdetect/pic14asm.lua
    ├── syntax/pic14asm.vim     → ~/.config/nvim/syntax/pic14asm.vim
    ├── indent/pic14asm.lua     → ~/.config/nvim/indent/pic14asm.lua
    ├── ftplugin/pic14asm.lua   → ~/.config/nvim/ftplugin/pic14asm.lua
    └── conf-plugs/pic_asm.lua  → ~/.config/nvim/lua/config/conf-plugs/pic_asm.lua
```

Todos los archivos ya apuntan a `/opt/tools-pic`:

- `picas.fish` busca el compilador en `/opt/tools-pic/pic-asm`.
- `ftplugin/pic14asm.lua` ejecuta `/opt/tools-pic/pic-asm` en `:PicAsmBuild`.
- `conf-plugs/pic_asm.lua` lanza `/opt/tools-pic/pic-asm-lsp`.
- `pic-asm` y `pic-asm-lsp` no dependen de su propia ruta: funcionan igual desde
  `/opt`, desde el home o desde un USB.

## Instalación automática

Requiere `gputils`, `fish`, `fzf`, `neovim` y `sudo`. Ejecuta los ejemplos de instalación desde `tools/embedded/pic/`.

```fish
bash ./instalar.sh
```

El script:

1. comprueba que existan `gpasm` y `fish`;
2. crea `/opt/tools-pic` e instala los dos ejecutables con permisos `755`;
3. respalda cada archivo de configuración que ya exista como `.bak-FECHA`;
4. instala la función Fish y los cinco archivos de Neovim;
5. crea los enlaces `~/.local/bin/pic-asm` y `~/.local/bin/pic-asm-lsp`;
6. verifica versiones y sintaxis.

Si no quieres que toque tu configuración, salta al apartado manual.

## Instalación manual

### 1. Ejecutables

```fish
sudo install -d -m755 /opt/tools-pic
sudo install -m755 ./opt/tools-pic/pic-asm     /opt/tools-pic/
sudo install -m755 ./opt/tools-pic/pic-asm-lsp /opt/tools-pic/
```

### 2. Enlaces de conveniencia (opcional)

```fish
mkdir -p ~/.local/bin
ln -sf /opt/tools-pic/pic-asm     ~/.local/bin/pic-asm
ln -sf /opt/tools-pic/pic-asm-lsp ~/.local/bin/pic-asm-lsp
```

### 3. Fish

```fish
install -Dm644 ./fish/functions/picas.fish \
    ~/.config/fish/functions/picas.fish
```

### 4. Neovim

```fish
set NVIM ~/.config/nvim
set SRC ./nvim

install -Dm644 $SRC/ftdetect/pic14asm.lua    $NVIM/ftdetect/pic14asm.lua
install -Dm644 $SRC/syntax/pic14asm.vim      $NVIM/syntax/pic14asm.vim
install -Dm644 $SRC/indent/pic14asm.lua      $NVIM/indent/pic14asm.lua
install -Dm644 $SRC/ftplugin/pic14asm.lua    $NVIM/ftplugin/pic14asm.lua
install -Dm644 $SRC/conf-plugs/pic_asm.lua   $NVIM/lua/config/conf-plugs/pic_asm.lua
```

No hay que tocar `lazy-lock.json` ni instalar plugins. Basta con reabrir Neovim.

## Verificación

```fish
/opt/tools-pic/pic-asm --version
/opt/tools-pic/pic-asm --devices | head
picas --help

cd /tmp
mkdir -p pic-prueba; cd pic-prueba
# guarda aquí un blink.asm con LIST P=16F877A
pic-asm blink.asm
test -s blink.hex; and echo "hex ok"
```

En Neovim, abrir el `.asm` y comprobar:

```vim
:set filetype?          " pic14asm
:lua =#vim.lsp.get_clients({bufnr=0})   " 1
:PicAsmDevices
```

Un error deliberado (`MOVLWX` en vez de `MOVLW`) debe aparecer como
`Error[181] Unknown opcode` en la línea correspondiente.

Debe dar lo mismo abrir desde `picas` (opción `07`) que directamente:

```fish
cd /tmp/pic-prueba
nvim blink.asm
```

Casos cubiertos por la detección, todos con LSP activo:

| Fuente | Filetype esperado |
| --- | --- |
| Con `LIST P=16F877A` | `pic14asm` |
| Con `PROCESSOR PIC16F877A` | `pic14asm` |
| Solo mnemónicos (`movwf`, `btfsc`, `banksel`…) | `pic14asm` |
| Ensamblador x86 (`mov eax, 1`, `int 0x80`) | `asm` |
| `.asm` nuevo y vacío | `asm` (`:PicAsmLsp` lo activa a mano) |

En el menú de `picas`, la opción `00` debe permitir cambiar de archivo sin salir;
Esc en el selector conserva el archivo que ya estaba abierto.

## Si ya tenías la versión en el home

La instalación anterior de esta máquina usa `~/.local/share/pic-tools`. Al
instalar esta carpeta:

1. los ejecutables de `/opt` pasan a ser los usados por Fish, Neovim y los
   enlaces de `~/.local/bin`;
2. la copia vieja del home se puede borrar:

```fish
rm -f ~/.local/share/pic-tools/pic-asm ~/.local/share/pic-tools/pic-asm-lsp
rmdir ~/.local/share/pic-tools 2>/dev/null
```

No borres la copia vieja antes de instalar la nueva: `picas` y el LSP quedarían
sin binario.

## Reversión

```fish
sudo rm -f /opt/tools-pic/pic-asm /opt/tools-pic/pic-asm-lsp
sudo rmdir /opt/tools-pic 2>/dev/null

rm -f ~/.local/bin/pic-asm ~/.local/bin/pic-asm-lsp
rm -f ~/.config/fish/functions/picas.fish
rm -f ~/.config/nvim/ftdetect/pic14asm.lua
rm -f ~/.config/nvim/syntax/pic14asm.vim
rm -f ~/.config/nvim/indent/pic14asm.lua
rm -f ~/.config/nvim/ftplugin/pic14asm.lua
rm -f ~/.config/nvim/lua/config/conf-plugs/pic_asm.lua
```

Los respaldos `.bak-FECHA` que crea `instalar.sh` se restauran moviéndolos a su
nombre original.

## Diferencias con la versión anterior

| Antes | Ahora |
| --- | --- |
| `~/.local/share/pic-tools/pic-asm` | `/opt/tools-pic/pic-asm` |
| `~/.local/share/pic-tools/pic-asm-lsp` | `/opt/tools-pic/pic-asm-lsp` |
| `picas.fish` con `$HOME/.local/share/pic-tools` | `picas.fish` con `/opt/tools-pic` |
| `ftplugin` con `vim.fn.expand("~/.local/share/pic-tools")` | `ftplugin` con `/opt/tools-pic` |
| LSP con `vim.fn.expand("~/.local/share/pic-tools/pic-asm-lsp")` | LSP con `/opt/tools-pic/pic-asm-lsp` |

El comportamiento es idéntico; solo cambia la ubicación de los ejecutables.
