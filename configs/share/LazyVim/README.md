# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

## Arduino en Neovim

- Mason gestiona `arduino-language-server`, `clangd` y `clang-format`. Arduino CLI usa `~/.arduino15/arduino-cli.yaml` y necesita tener instalado el core de la placa.
- El archivo principal debe tener el nombre de la carpeta: `Sketch/Sketch.ino`. Configura la placa por sketch; por ejemplo, para un **ESP32 Dev Module**:

  ```bash
  /usr/bin/arduino-cli board attach -b esp32:esp32:esp32 '/ruta/absoluta/Sketch'
  ```

  El comando guarda la placa en `sketch.yaml`. Abre el `.ino` en Neovim y consulta `:LspInfo`. Para cambiar de placa, vuelve a ejecutar `board attach` con el FQBN correcto y reinicia Neovim.
- none-ls usa `clang-format` en `.ino` al guardar o con `:LazyFormat`. También funciona con un `.ino` suelto aunque Arduino CLI no pueda abrirlo como sketch.
- Arduino Language Server 0.7.7 no entiende las ediciones de autocompletado con rangos separados de inserción y reemplazo. La configuración desactiva esa opción solo para Arduino.

Verificado el 2026-12-05 con Neovim 0.12.6 y Arduino CLI 1.5.1: autocompletado de `digitalWrite`, diagnóstico de símbolo no declarado y formateo al guardar; información de `pinMode` en ESP32 y en una copia de Mini Arcade. Los archivos sin carpeta de sketch o sin placa conservaron el formateo y mostraron un aviso. No se probó la carga a hardware.

## Autocompletado local (Ollama + minuet-ai.nvim)

- `lua/plugins/minuet.lua`: spec de `milanglacier/minuet-ai.nvim`. Solo frontend de texto fantasma (virtual text, FIM); no se integra como fuente de blink.cmp y no hay chat ni agentes.
- Modelo: `qwen2.5-coder:3b` en Ollama, endpoint `http://localhost:11434/v1/completions` con `provider = "openai_fim_compatible"`. `context_window = 512`, `throttle = 500`, `debounce = 300`, `max_tokens = 56`, `top_p = 0.9`.
- `auto_trigger_ft` cubre los lenguajes con LSP en `lua/config/lsp_servers.lua` y `roslyn.nvim`: lua, python, cs, c, cpp, javascript(react), typescript(react), bash, sh, php, java, html, css, scss, less, json, jsonc y arduino (`.ino`). Markdown queda fuera. `pic14asm` también queda fuera: el modelo no conoce MPASM y generaría ruido.
- Keymaps (solo en los filetypes de la lista): `<A-y>` acepta todo, `<A-u>` acepta una línea, `<A-]>` siguiente/manual, `<A-[>` anterior, `<A-e>` descarta. `<A-t>` (normal e insertar) o `mt` (normal) alternan el texto fantasma en el buffer actual (están en `lua/config/keymaps/keys-plugins.lua`). `<A-l>` se descartó porque Hyprland lo usa para foco a la izquierda; `<A-u>` está libre en Hyprland.
- `show_on_completion_menu` se deja en su valor por defecto (`false`): el texto fantasma no se muestra mientras el menú de blink.cmp está abierto.
- Requisito: el servicio `ollama` activo. Si no hay sugerencias, revisar `ollama ps`, el filetype y que `Alt` llegue a Neovim (`Ctrl-V` + `Alt-y` debe mostrar `^[y`).
- Ollama corre como servicio de sistema sin variables `OLLAMA_*`; no se creó ningún override con sudo.

