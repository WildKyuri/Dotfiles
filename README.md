<div align="center">

# Dotfiles

Personal Arch Linux and Windows workstation setup: desktop shell, editor, terminal, embedded toolchains and small utilities.

[Desktop](#desktop-environment--window-management) ·
[Neovim](#neovim--development-environment) ·
[Terminal](#terminal--shell) ·
[Embedded](#embedded-development-tools) ·
[Documents](#document-processing) ·
[Utilities](#system-utilities) ·
[Installation](#installation--requirements)

</div>

![Arch Linux workstation running Hyprland, fastfetch and a transparent terminal](docs/img/readme/environment.webp)

This repository is a working collection of configurations and tools, not a single
installer. Each directory is used independently: some files are copied by hand into
the target application, while the tools under `tools/` ship their own installers and
documentation.

## At a glance

| Area | What it contains | Location |
| --- | --- | --- |
| Desktop | Caelestia layer for Hyprland, standalone Hyprland profiles, Waybar, EWW, Rofi, SwayNC | [`configs/arch`](./configs/arch) |
| Editor | LazyVim-based Neovim configuration with LSP, DAP, snippets and embedded tooling | [`configs/share/LazyVim`](./configs/share/LazyVim) |
| Terminal | Fish, zsh, Powerlevel10k, Kitty, WezTerm, Windows Terminal, Kanata, fastfetch | [`configs/arch/fish`](./configs/arch/fish), [`configs/arch/zsh`](./configs/arch/zsh), [`configs/arch/kitty`](./configs/arch/kitty), [`configs/windows`](./configs/windows) |
| Embedded | Arduino/ESP/ATtiny upload helpers, PIC16 assembler and language server | [`tools/embedded`](./tools/embedded) |
| Documents | PDFX command-line suite for converting, merging, extracting and splitting PDFs | [`tools/documents/pdfx`](./tools/documents/pdfx) |
| Maintenance | Arch/AUR and Caelestia update and rebuild helper | [`tools/system/caelestia-updater`](./tools/system/caelestia-updater) |
| Platforms | Arch Linux (primary) and Windows | — |

## Repository layout

```text
Dotfiles/
├── configs/
│   ├── arch/
│   │   ├── caelestia/       # current Caelestia layer for Hyprland
│   │   ├── hyprland/        # standalone Hyprland profiles: pc/ and laptop/
│   │   ├── waybar/          # Waybar layouts: horizontal, vertical, 3-monitor, laptop
│   │   ├── eww/             # Spotify player and cheat-sheet widgets
│   │   ├── rofi/            # launcher themes and wallust integration
│   │   ├── swaync/          # notification center configuration
│   │   ├── kitty/           # Kitty terminal and theme collection
│   │   ├── fish/            # Fish startup config, plugins and Obsidian helpers
│   │   ├── zsh/             # zshrc, Powerlevel10k prompts and plugin sources
│   │   ├── yazi/            # Yazi file manager theme
│   │   ├── wiremix/         # WireMix audio mixer theme
│   │   └── fastfetch/       # fastfetch layout, ASCII art and PNG logos
│   ├── bspwm-general/       # alternative X11 setup (bspwm, sxhkd, Polybar, Picom)
│   ├── share/
│   │   ├── LazyVim/         # Neovim configuration
│   │   └── kanata/          # Caps Lock tap-hold and scroll layer
│   ├── plantuml/            # PlantUML theme
│   └── windows/             # GlazeWM, WezTerm and Windows Terminal
├── tools/
│   ├── embedded/
│   │   ├── arduino/         # AVR, ESP and ATtiny helpers
│   │   └── pic/             # PIC16 assembler, LSP and editor integration
│   ├── documents/pdfx/      # PDF command-line suite
│   └── system/caelestia-updater/
├── docs/
│   ├── nvim.md              # Neovim setup and embedded integrations
│   ├── gerenal.md           # older general notes
│   └── img/                 # screenshots used by the documentation
└── README.md
```

## Desktop Environment & Window Management

The Arch configurations are not one interchangeable set. `configs/arch/caelestia`
is the personal layer for the current Caelestia desktop; the Hyprland, Waybar and
bspwm trees are complete alternative profiles kept for other machines and previous
setups.

### Caelestia layer

These files override Caelestia defaults without replacing the shell itself. They are
intended for `~/.config/caelestia` on a machine where Caelestia and Hyprland are
already installed.

| File | Purpose |
| --- | --- |
| [`hypr-user.lua`](./configs/arch/caelestia/hypr-user.lua) | Personal Hyprland layer loaded after Caelestia defaults: keyboard layout, pointer sensitivity and layout switching |
| [`hypr-vars.lua`](./configs/arch/caelestia/hypr-vars.lua) | Caelestia variable overrides: volume step, window opacity, special workspaces and keybinds |
| [`shell.json`](./configs/arch/caelestia/shell.json) | Shell preferences: idle timeouts, lock and display power actions, toast settings |
| [`monitors/`](./configs/arch/caelestia/monitors) | Per-monitor shell overrides for `DP-1`, `DP-2` and `HDMI-A-1` |
| [`user-config.fish`](./configs/arch/caelestia/user-config.fish) | Fish configuration used by the shell session |
| [`scripts/`](./configs/arch/caelestia/scripts) | Helper scripts, including floating-window focus toggling |

### Standalone Hyprland profiles

[`configs/arch/hyprland`](./configs/arch/hyprland) contains two complete profiles:

- **`pc/`** — desktop profile with monitor layout, multimedia keys, GPU and Spotify
  scripts, and a floating-focus toggle.
- **`laptop/`** — laptop profile with battery, brightness and CPU scripts.

Each profile includes `hyprland.conf`, `hypridle.conf`, `hyprlock.conf`,
`hyprpaper.conf`, a `UserConfigs/` directory and the scripts referenced by the
keybinds. The main configuration sources its files from `~/.config/hypr`.

### Waybar layouts

[`configs/arch/waybar`](./configs/arch/waybar) provides alternative bar layouts for
the standalone Hyprland setup: horizontal, vertical, a three-monitor layout and a
laptop configuration. The layouts include custom modules, a media player module and
wallust-generated styles.

### Supporting desktop components

| Component | Location | Notes |
| --- | --- | --- |
| EWW widgets | [`configs/arch/eww`](./configs/arch/eww) | Spotify mini-player and cheat-sheet overlays with alternate color themes |
| Rofi | [`configs/arch/rofi`](./configs/arch/rofi) | Launcher configuration, KooL-style themes and wallust palette files |
| SwayNC | [`configs/arch/swaync`](./configs/arch/swaync) | Notification center layout, icons and style |
| WireMix | [`configs/arch/wiremix`](./configs/arch/wiremix) | Audio mixer theme matching the desktop palette |
| Yazi | [`configs/arch/yazi`](./configs/arch/yazi) | File manager theme using the Dracula flavor |
| PlantUML | [`configs/plantuml/aurora.puml`](./configs/plantuml/aurora.puml) | PlantUML theme for diagrams that match the desktop palette |

### bspwm (alternative X11 setup)

[`configs/bspwm-general`](./configs/bspwm-general) is an older X11 configuration:
bspwm, sxhkd, Polybar, Picom and status scripts. It is independent of the Wayland
setups and is kept as an alternative, not as the current desktop.

### Windows

[`configs/windows`](./configs/windows) contains the Windows-side setup:

| File | Purpose |
| --- | --- |
| [`GlazeWM/config.yaml`](./configs/windows/GlazeWM/config.yaml) | Tiling window manager rules, gaps and focus behavior |
| [`GlazeWM/vanilla-clear`](./configs/windows/GlazeWM/vanilla-clear) | Zebar status bar theme |
| [`wezterm/wezterm.lua`](./configs/windows/wezterm/wezterm.lua) | WezTerm font, opacity toggle and rendering options |
| [`WindosTerminal/settings.json`](./configs/windows/WindosTerminal/settings.json) | Windows Terminal profiles, colors and font |
| [`WindosTerminal/profile.ps1`](./configs/windows/WindosTerminal/profile.ps1) | PowerShell prompt, Terminal-Icons and PSReadLine setup |

## Neovim & Development Environment

The Neovim configuration is based on LazyVim and is located in
[`configs/share/LazyVim`](./configs/share/LazyVim). It is a full configuration, not
just a set of options: plugins, keymaps, language servers, formatting, debugging and
file-type support live in `lua/`, `ftdetect/`, `ftplugin/`, `indent/` and `syntax/`.

![Neovim with the Aurora colorscheme and the LazyVim configuration](docs/img/readme/neovim.webp)

| Capability | Implementation |
| --- | --- |
| Completion and snippets | `blink.cmp`, LuaSnip, `friendly-snippets` and custom snippets |
| Language servers | Mason, `mason-lspconfig` and `nvim-lspconfig` |
| Formatting and linting | `none-ls` with formatters such as `prettierd`, `black` and `clang-format` |
| Debugging | `nvim-dap` with `nvim-dap-ui` and Mason DAP adapters |
| Navigation | Snacks picker and explorer, Oil, Aerial, Bufferline |
| Git | Gitsigns and LazyVim Git extras |
| Sessions and terminal | Auto-session and ToggleTerm |
| Markdown and notes | Obsidian, Markdown Preview, LaTeX/Obsidian snippets |
| Colorschemes | Aurora (active), Catppuccin, Kanagawa and Nightfox |

The configured language set covers HTML, CSS, JavaScript, TypeScript, PHP, Python,
C/C++, C#, Java, Lua, JSON, Tailwind, shell scripts, Arduino and PIC16 assembly.
Formatters and language servers are installed through Mason; the server list is kept
in [`lua/config/lsp_servers.lua`](./configs/share/LazyVim/lua/config/lsp_servers.lua).

### Embedded integrations

- **Arduino**: Mason manages `arduino-language-server` and `clangd`; `none-ls` uses
  `clang-format` for `.ino` files. Arduino CLI needs the board configured in
  `sketch.yaml` with `arduino-cli board attach`.
- **PIC14 assembly**: dedicated file-type detection, syntax, indentation, an LSP
  client for `/opt/tools-pic/pic-asm-lsp`, and the `:PicAsmLsp`, `:PicAsmBuild`,
  `:PicAsmSimulide` and `:PicAsmDevices` commands.

Both integrations are described in [`docs/nvim.md`](./docs/nvim.md), including the
required tools and the file-type detection rules.

### Neovim setup

Copy the configuration into the Neovim configuration directory:

```bash
# Linux
mkdir -p ~/.config/nvim
cp -r configs/share/LazyVim/. ~/.config/nvim/
```

On Windows, copy the same contents to `%LOCALAPPDATA%\nvim`. Then start `nvim` and
let LazyVim install the plugins. Requirements are documented in
[`docs/nvim.md`](./docs/nvim.md): Neovim 0.11 or newer, Node.js and npm, a Nerd Font,
`fd`, `fzf`, `ripgrep` and a C compiler for Windows.

## Terminal & Shell

### Fish

[`configs/arch/fish`](./configs/arch/fish) mirrors the Fish configuration for the
Arch workstation. It belongs under `arch/` because the startup file includes
Pacman abbreviations, Caelestia integration and aliases for tools installed in
`/opt`. It includes `config.fish`, the `fish_plugins` manifest, the Autopair and
Sudope plugin files, and the autoloaded functions in `functions/`.

| Commands | What they do |
| --- | --- |
| `o`, `onote`, `orecent`, `osearch`, `oedit` | Open the Obsidian menu, browse recent or existing notes, search their contents and edit in Neovim |
| `onew`, `orename`, `omove`, `odel`, `orestore` | Create, rename, move, trash and restore notes |
| `oexport`, `odoctor` | Export notes to PDF and diagnose the Obsidian CLI setup |
| `ardu`, `picas` | Open Fish menus for the [Arduino](./tools/embedded/arduino/LEEME.md) and [PIC16](./tools/embedded/pic/LEEME.md) toolchains |

Review and merge `config.fish`, `conf.d/`, `functions/` and `fish_plugins` into
`~/.config/fish/`. `fish_variables`, local backups and credentials are excluded.
The Obsidian helpers use the Obsidian CLI and `fzf`; text search uses `ripgrep`
and editing uses Neovim. Check the active vault before using commands that change
notes when more than one vault is open. `oexport` also needs Python 3 and Better
Export PDF in a running Obsidian instance. Keep its JavaScript and Python helpers
alongside the Fish functions under `~/.config/fish/functions/`. Export temporarily
changes a note's CSS classes and can replace an existing PDF at the output path.

The bundled plugin notices are in [`THIRD-PARTY-LICENSES`](./configs/arch/fish/THIRD-PARTY-LICENSES).
Verification covered syntax, Fish autoload paths, vault lookup with
`OBSIDIAN_VAULT`, and CSS changes and restoration on a temporary note. Live
Obsidian exports and hardware workflows were not run.

### zsh

[`configs/arch/zsh`](./configs/arch/zsh) contains the zsh configuration used on Arch:

- `zshrc` with aliases based on `lsd`, `bat`, `yazi`, `pdfx`, Arduino helpers and
  the custom `PATH` entries.
- Powerlevel10k prompt configurations for the user and root accounts
  (`p10k.zsh-user`, `p10k.zsh-root`).
- Vendored plugin sources: `zsh-autosuggestions`, `zsh-autocomplete`,
  `zsh-syntax-highlighting`, `zsh-sudo`, plus the zsh 5.9.2 support files and
  completions.

The file contains machine-specific absolute paths (`/home/ky`, `/opt/...`); review
them before reusing it on another system. See the
[zsh configuration](./configs/arch/zsh/zshrc) and the prompt files directly.

### Terminals

| Terminal | Files | Notes |
| --- | --- | --- |
| Kitty | [`configs/arch/kitty`](./configs/arch/kitty) | Hack Nerd Font, custom color include and a large set of theme presets |
| WezTerm | [`configs/windows/wezterm`](./configs/windows/wezterm) | Windows/Linux terminal with opacity toggle and OpenGL rendering |
| Windows Terminal | [`configs/windows/WindosTerminal`](./configs/windows/WindosTerminal) | Profiles, CoolNight colors, font and PowerShell prompt |

### File manager

![Yazi browsing the repository configuration directory](docs/img/readme/yazi.webp)

[`configs/arch/yazi`](./configs/arch/yazi) holds the Yazi flavor and theme files.
The file manager is used from the terminal and follows the same dark palette as the
desktop.

### Input and system information

[`configs/share/kanata/config.kbd`](./configs/share/kanata/config.kbd) remaps Caps
Lock: tap for Escape, hold for a scroll layer with mouse-wheel actions. It requires
Kanata and is loaded by the standalone Hyprland profiles.

[`configs/arch/fastfetch`](./configs/arch/fastfetch) defines the fastfetch layout,
including ASCII art and PNG logos, and is the configuration shown in the screenshot
at the top of this README.

## Embedded Development Tools

### Arduino, ESP and ATtiny

[`tools/embedded/arduino`](./tools/embedded/arduino) provides upload helpers and
example sketches for Arduino AVR boards, ESP32/ESP8266 and ATtiny:

| Command | Target |
| --- | --- |
| `arduino-upload -p /dev/ttyACM0` | Arduino AVR boards |
| `esp-upload esp32 -p /dev/ttyUSB0` | ESP32 (also supports `8266` and `c3`; adapt the board and port) |
| `attiny-upload -p /dev/ttyACM1` | ATtiny through ArduinoISP |
| `arduino-ports` | List available serial ports |
| `arduino-monitor --help` | Serial monitor help |

The installer checks `arduino-cli`, Python and bash, verifies the AVR, ESP32,
ESP8266 and `diy_attiny` cores, installs the helpers into `/opt/tools-arduino`,
creates command links in `/usr/local/bin`, copies the example sketches to
`~/Arduino/ejemplos-tools` and optionally adds the user to the `uucp` group. It does
not update existing cores or change ATtiny fuses.

```bash
cd tools/embedded/arduino
./instalar.sh
```

Read [`LEEME.md`](./tools/embedded/arduino/LEEME.md) before installing. The example
sketches are in [`ejemplos/`](./tools/embedded/arduino/ejemplos).

### PIC16

[`tools/embedded/pic`](./tools/embedded/pic) is a PIC16 toolchain built around
gpasm/gputils:

- `pic-asm` — assembles `.asm` sources and produces a `.hex` for SimulIDE.
- `pic-asm-lsp` — a language server for PIC14 assembly, consumed by Neovim.
- `picas` — a Fish + fzf menu for selecting, editing and assembling `.asm` files.
- Neovim support — file-type detection, syntax, indentation, ftplugin and the PIC
  LSP client.

The installer places the two executables in `/opt/tools-pic`, installs the Fish
function and Neovim files, and creates convenience links in `~/.local/bin`. It
requires `gputils`, `fish`, `fzf`, Neovim and `sudo`; the manual procedure and
rollback steps are documented in [`LEEME.md`](./tools/embedded/pic/LEEME.md).

```bash
cd tools/embedded/pic
bash ./instalar.sh
```

The Neovim side is installed from [`tools/embedded/pic/nvim`](./tools/embedded/pic/nvim)
and integrates with the LazyVim configuration through
[`lua/config/conf-plugs/pic_asm.lua`](./tools/embedded/pic/nvim/conf-plugs/pic_asm.lua).

## Document Processing

PDFX is a modular PDF suite for the terminal. The installer places the `pdfx`
entry point in `/opt/pdfx` and links it from `/usr/local/bin`.

| Command | Operation |
| --- | --- |
| `pdfx -c -o document *.jpg` | Convert images to PDF |
| `pdfx -u -o combined *.pdf` | Merge PDFs with QPDF |
| `pdfx -e -r 3-z -o document file.pdf` | Extract a page range |
| `pdfx -s -o pages file.pdf` | Split one page per file |
| `pdfx -b 3 -o parts file.pdf` | Split into blocks of three pages |
| `pdfx -i file.pdf` | Show document information |
| `pdfx -h` | Show help |

Split operations require new output directories, and existing files are not
overwritten. Requirements are `img2pdf`, Poppler (`pdfinfo`) and `qpdf`. The
installer asks for `sudo` only when it needs to write to `/opt` or `/usr/local/bin`.

```bash
cd tools/documents/pdfx
bash instalar.sh
```

The verified behavior, limitations and the QPDF-based merge change are recorded in
[`LEEME.md`](./tools/documents/pdfx/LEEME.md). The original `pdfs.sh` launcher is
kept at the root of the tool directory for reference.

## System Utilities

[`tools/system/caelestia-updater`](./tools/system/caelestia-updater) is a Bash
updater for Arch Linux and Caelestia. It updates Arch and AUR packages with `yay`,
checks Qt and Sndio compatibility, rebuilds `quickshell-git`, `caelestia-shell` and
`libcava` when required, checks for missing libraries with `ldd`, and restarts
Caelestia only if it was running and something was rebuilt.

| Mode | Command |
| --- | --- |
| Full update | `actualizar-caelestia` |
| Repair the current incompatibility only | `actualizar-caelestia --reparar` |
| Check without updating | `actualizar-caelestia --comprobar` |
| Force a full rebuild | `actualizar-caelestia --forzar` |

The installer creates `~/.local/bin/actualizar-caelestia` as a symbolic link and
does not overwrite existing files. Logs are stored in
`~/.local/state/actualizador-caelestia/`. See
[`LEEME.md`](./tools/system/caelestia-updater/LEEME.md) for the full behavior and
removal procedure.

```bash
cd tools/system/caelestia-updater
./instalar.sh
```

## Installation & Requirements

There is no repository-wide installer. Configurations are copied into the target
application; tools are installed from their own directories. The installers may
write to `/opt`, `/usr/local/bin` or `~/.local/bin` and may call `sudo`; read the
corresponding `LEEME.md` and review the script before running it.

| Component | Platform | Requirements | Entry point |
| --- | --- | --- | --- |
| Caelestia layer | Arch Linux | Hyprland and an existing Caelestia installation | Copy [`configs/arch/caelestia`](./configs/arch/caelestia) to `~/.config/caelestia` |
| Standalone Hyprland | Arch Linux | Hyprland and the applications referenced by the profile | Copy `pc/` or `laptop/` to `~/.config/hypr` |
| Waybar layouts | Arch Linux | Waybar, playerctl and the custom modules | Copy one layout to `~/.config/waybar` |
| bspwm profile | X11 | bspwm, sxhkd, Polybar and Picom | Copy [`configs/bspwm-general`](./configs/bspwm-general) into the X11 configuration |
| Neovim | Linux / Windows | Neovim 0.11+, Node.js and npm, Nerd Font, `fd`, `fzf`, `ripgrep` | Copy [`configs/share/LazyVim`](./configs/share/LazyVim) to the Neovim config directory |
| zsh | Linux | zsh, Powerlevel10k, the plugins referenced by `zshrc` | Copy the files and adapt absolute paths |
| Windows desktop | Windows | GlazeWM, Zebar, WezTerm, Windows Terminal | Copy [`configs/windows`](./configs/windows) |
| Arduino tools | Arch Linux | `arduino-cli`, Python, bash and the boards' cores | [`tools/embedded/arduino/instalar.sh`](./tools/embedded/arduino/instalar.sh) |
| PIC16 tools | Arch Linux | `gputils`, `fish`, `fzf`, Neovim, `sudo` | [`tools/embedded/pic/instalar.sh`](./tools/embedded/pic/instalar.sh) |
| PDFX | Arch Linux | `img2pdf`, Poppler, `qpdf` | [`tools/documents/pdfx/instalar.sh`](./tools/documents/pdfx/instalar.sh) |
| Caelestia updater | Arch Linux | `yay` and the Caelestia package set | [`tools/system/caelestia-updater/instalar.sh`](./tools/system/caelestia-updater/instalar.sh) |

## Documentation

| Document | Contents |
| --- | --- |
| [`docs/nvim.md`](./docs/nvim.md) | Neovim installation, structure, keybindings, Arduino and PIC14 integration |
| [`tools/embedded/arduino/LEEME.md`](./tools/embedded/arduino/LEEME.md) | Arduino/ESP/ATtiny installer and upload commands |
| [`tools/embedded/pic/LEEME.md`](./tools/embedded/pic/LEEME.md) | PIC16 toolchain, Neovim integration, manual install and rollback |
| [`tools/documents/pdfx/LEEME.md`](./tools/documents/pdfx/LEEME.md) | PDFX commands, dependencies and verified behavior |
| [`tools/system/caelestia-updater/LEEME.md`](./tools/system/caelestia-updater/LEEME.md) | Updater modes, rebuild logic, logs and removal |

## Notes

- `configs/arch/caelestia` is the current desktop layer. The standalone Hyprland,
  Waybar and bspwm trees are alternative profiles, not active configurations.
- Several files reference machine-specific paths, mainly `/home/ky` and `/opt`.
  Adjust them before using the configuration on another machine.
- Windows configurations are independent of the Arch setup. GlazeWM and Zebar are
  not used on Linux, and the Hyprland profiles are not used on Windows.
