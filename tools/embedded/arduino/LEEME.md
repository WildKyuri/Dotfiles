# Arduino-opt

En Arch Linux, ejecutar `./instalar.sh` sin sudo. Verifica comandos y cores, solicita autorización para instalar faltantes y valida perfiles. No actualiza cores existentes. Para diy_attiny:avr, si falta, se necesita la URL original del índice o que ya esté configurada en Arduino CLI. No se sustituye por otro core.

Ejemplos por defecto en ~/Arduino/ejemplos-tools; se conservan sketches existentes. Ejecutar desde la carpeta de cada sketch:

- Arduino: `arduino-upload -p /dev/ttyACM0`
- ESP: `esp-upload esp32 -p /dev/ttyUSB0` (GPIO2; adaptar al modelo, especialmente C3/8266).
- ATtiny: `attiny-upload -p /dev/ttyACM1` (PB0, LED externo con resistencia; requiere ArduinoISP preparado y cableado correcto; no cambia fusibles).

Consultar puertos con `arduino-ports`, ayuda con `arduino-monitor --help`. Ajustar puerto real antes de cargar. Los ejemplos Blink no requieren bibliotecas externas. Para retirar herramientas: `./desinstalar.sh`; conserva cores y ejemplos. Si hay comandos antiguos en PATH, revisar `type -a arduino-upload`. El instalador puede reemplazar los cinco archivos en /opt/tools-arduino; guarda copia previa si tienes cambios locales.
