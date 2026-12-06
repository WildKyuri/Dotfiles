# Actualizador Caelestia

Actualiza Arch Linux y los paquetes AUR, detecta cambios incompatibles de Qt o Sndio y recompila la pila de Caelestia cuando corresponde.

## Instalación

Desde `tools/system/caelestia-updater/`, ejecutar como usuario normal:

```bash
./instalar.sh
```

El instalador crea el comando `~/.local/bin/actualizar-caelestia` como enlace simbólico. No sobrescribe archivos existentes.

## Uso

Actualización completa:

```bash
/home/ky-caelestia/.local/bin/actualizar-caelestia
```

Reparar la incompatibilidad actual sin volver a actualizar todo el sistema:

```bash
/home/ky-caelestia/.local/bin/actualizar-caelestia --reparar
```

Solo comprobar:

```bash
/home/ky-caelestia/.local/bin/actualizar-caelestia --comprobar
```

Forzar la recompilación completa:

```bash
/home/ky-caelestia/.local/bin/actualizar-caelestia --forzar
```

La herramienta se ejecuta sin `sudo`. `yay` solicita autorización cuando Pacman la necesita. Las recompilaciones limpias pueden tardar varios minutos.

## Qué hace

1. Guarda las versiones actuales de Qt y Sndio.
2. Ejecuta `yay -Syu --devel` en el modo normal para incluir paquetes `-git`.
3. Comprueba `quickshell --private-check-compat`.
4. Recompila `quickshell-git` y `caelestia-shell` si cambió Qt.
5. Recompila `libcava` y `caelestia-shell` si cambió Sndio o hay un enlace roto.
6. Busca bibliotecas ausentes con `ldd`.
7. Reinicia Caelestia en modo desacoplado si estaba ejecutándose y hubo recompilaciones.

Los registros se conservan en `~/.local/state/actualizador-caelestia/`. Si la actualización devuelve un error distinto del hook conocido, la herramienta repara lo posible pero conserva el código de error y pide revisar el registro.

## Desinstalación

Desde la misma carpeta:

```bash
./desinstalar.sh
```

Solo elimina el enlace `~/.local/bin/actualizar-caelestia` después de pedir confirmación. Conserva el proyecto, los paquetes y los registros.
