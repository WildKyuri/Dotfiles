![Workspace](./docs/img/2.png)
![Workspace](./docs/img/3.png)

# :city_sunset: Dotfiles

## Repository layout

```text
Dotfiles/
├── configs/
│   ├── arch/
│   ├── bspwm-general/
│   ├── plantuml/
│   ├── share/
│   │   └── LazyVim/
│   └── windows/
├── tools/
│   ├── embedded/
│   │   ├── arduino/
│   │   └── pic/
│   ├── documents/
│   │   └── pdfx/
│   └── system/
│       └── caelestia-updater/
├── docs/
├── .gitignore
└── README.md
```

- [`configs/`](./configs): application and system configuration files.
- [Arduino](./tools/embedded/arduino/LEEME.md): installer, examples and upload helpers for Arduino, ATtiny, and ESP.
- [PIC](./tools/embedded/pic/LEEME.md): assembler, language server and editor integration for PIC16.
- [PDFX](./tools/documents/pdfx/LEEME.md): PDF conversion, merging and other document operations.
- [Caelestia updater](./tools/system/caelestia-updater/LEEME.md): Arch and Caelestia update tool.
- [`docs/`](./docs): guides and screenshots.

The installers use the package layouts copied from `~/Documentos/herramientas/`. The original Arduino upload scripts and `pdfs.sh` are still present at the top of their respective tool directories.

Verification: Git identified all 12 renames. The original file inventory, executable modes, local links, and script and Lua syntax were checked without running the installers.

Here you will find many configs for:

- Tools
  - nvim
  - zsh
  - powerlevel10k
  - fastfetch

- Terminals
  - kitty
  - wezterm
  - Windows Powershell

- Tiling Windows Manager
  - GlazeWM (Windows)
  - Hyprland (Arch)

## Hyprland

All configs for: (**pc** / **laptop** )

- waybar
- hyprlock
- hyprpaper
- hypridle
- swaync

## Neovim

The [LazyVim configuration](./configs/share/LazyVim) includes Arduino and PIC14 support from [Nvim-PersonalAcces](https://github.com/WildKyuri/Nvim-PersonalAcces/tree/6a98fccb9d40b2072af139251d36403e97254cd1). See the [Neovim guide](./docs/nvim.md) for setup and language-server requirements.

### :diamonds: Requirements and tools

- NodeJS & npm
- Nerd Fonts (Hack Nerd Font)
- C compiler (environment variables Win)
  - https://github.com/niXman/mingw-builds-binaries/releases
- fd
- fzf
- ripgrep
