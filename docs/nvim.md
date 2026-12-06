![Workspace](./img/2.png)
![Workspace](./img/3.png)

# :city_sunset: Dotfiles

These files are for the config I've been using for Neovim to learn
and work in some small projects.

- html
- css
- js
- php
- python
- C#
- C/C++

## :eyes: How to setup

### General Instalation

- **Neovim**
  - NodeJS & npm
  - Nerd Fonts (Hack Nerd Font)
    - https://github.com/williamboman/mason-lspconfig.nvim
  - C compiler (environment variables)
    - https://github.com/niXman/mingw-builds-binaries/releases (x86 64 posix seh msvcrt)

## :rocket: Installation

Clone the repository.

```bash
https://github.com/WildKyuri/Dotfiles.git
```

Copy the contents of [`configs/share/LazyVim/`](../configs/share/LazyVim) to your Neovim configuration directory:

- Windows: `$env:LOCALAPPDATA\nvim\`
- Linux: `~/.config/nvim`

Launch:

```bash
nvim
```

### :crystal_ball: Structure

```
📂 Path Config
.
├── init.lua
├── ftdetect/
├── ftplugin/
├── indent/
├── syntax/
├── lua
│   ├── 📂config
│   ├── 📂keymaps
│   │   │   ├── 🔰keys-general.lua
│   │   │   ├── 🔰keys-plugins.lua
│   │   │   ├── 🔰keys-snacks.lua
│   │   │   └── 🔰keys-toggleterm.lua
│   │   ├── 📂conf-plugs
│   │   │   ├── 📂dap
│   │   │   │   ├── 🔰csharp.lua
│   │   │   │   ├── 🔰dap_setup.lua
│   │   │   │   ├── 🔰init.lua
│   │   │   │   └── 🔰python.lua
│   │   │   ├── 🔰autosessions.lua
│   │   │   ├── 🔰gitsigns.lua
│   │   │   ├── 🔰mason.lua
│   │   │   ├── 🔰null_ls.lua
│   │   │   ├── 🔰pic_asm.lua
│   │   │   ├── 🔰toggleterm.lua
│   │   │   └── 🔰ui.lua
│   │   ├── 🔰init.lua
│   │   ├── 🔰autocmds.lua
│   │   ├── 🔰keymaps.lua
│   │   ├── 🔰lazy.lua
│   │   ├── 🔰lsp_servers.lua
│   │   └── 🔰options.lua
│   └── 📂plugins
        ├── 📂snippets
│       │   ├── 🔰latexObs.lua
│       │   ├── 🔰mermaid.lua
│       │   ├── 🔰obsidian.lua
│       │   └── 🔰progra.lua
│       ├── 📂themes
│       │   ├── 🔰catpuccin.lua
│       │   ├── 🔰init.lua
│       │   ├── 🔰kaganawa.lua
│       │   └── 🔰nightfox.lua
│       ├── 🔰autocompletations.lua
│       ├── 🔰debugging.lua
│       ├── 🔰files.lua
│       ├── 🔰luasnip.lua
│       ├── 🔰mason.lua
│       ├── 🔰snacks.lua
│       ├── 🔰someothers.lua
│       ├── 🔰ui.lua
│       └── 🔰utilities.lua
└── 🔰stylua.toml
```

## Customization

- Lualine
  - https://github.com/nvim-lualine/lualine.nvim/blob/master/THEMES.md#codedark
- Dashboard
  - https://github.com/nvimdev/dashboard-nvim/wiki/Ascii-Header-Text
  - https://www.w3schools.com/charsets/ref_utf_symbols.asp

  <!--
  Adding Snippets
  https://www.youtube.com/watch?v=FmHhonPjvvA&t=5s
  -->

## Arduino en Neovim

Mason gestiona `arduino-language-server` y `clangd`; none-ls usa `clang-format` para `.ino` al guardar o con `:LazyFormat`. Arduino CLI necesita el core de la placa y usa `~/.arduino15/arduino-cli.yaml`.

El archivo principal debe llamarse igual que su carpeta (`Sketch/Sketch.ino`). Selecciona la placa en `sketch.yaml` con `arduino-cli board attach`. Ejemplo para un ESP32 Dev Module:

```bash
/usr/bin/arduino-cli board attach -b esp32:esp32:esp32 '/ruta/absoluta/Sketch'
```

Comprueba el servidor con `:LspInfo`. Los `.ino` sueltos conservan el formateo. La configuración desactiva los rangos separados de inserción y reemplazo para evitar que Arduino Language Server 0.7.7 se cierre al completar.

## Ensamblador PIC14 en Neovim

Con Neovim 0.11 o posterior y el ejecutable `/opt/tools-pic/pic-asm-lsp` del [paquete PIC](../tools/embedded/pic/LEEME.md), el servidor se adjunta a los archivos detectados como `pic14asm`. La detección reconoce directivas de MPASM/gpasm, cabeceras de gputils y combinaciones de mnemónicos o registros PIC.

Si un `.asm` no se detecta automáticamente, `:PicAsmLsp` activa el tipo de archivo y el servidor en ese búfer. `:LspInfo` muestra el cliente `pic14asm`.
