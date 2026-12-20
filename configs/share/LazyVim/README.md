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
