#!/usr/bin/env python3
"""Ajusta las cssclasses de una nota para exportar a PDF y las restaura después.

Uso:
    oexport-css.py apply   <nota.md> <tema|sin-tema> <respaldo>
    oexport-css.py restore <nota.md> <respaldo>

Modos:
    tema      deja la nota como está y añade `pdf-white-text` (texto claro sobre el tema).
    sin-tema  deja `daily`, quita el color y pone `impresion` (papel blanco, texto negro).

Solo actúa si la nota tiene `daily` en cssclasses. Antes de escribir guarda el
archivo original completo en <respaldo>; `restore` lo devuelve byte a byte.
"""

import shutil
import sys
from pathlib import Path

COLORES = {
    "sakura", "oceano", "menta", "galaxia", "cyber", "bosque", "aurora",
    "morado", "naranja", "azulCeleste", "carbon", "desierto", "volcan", "rojo",
}
# El CSS de pdf-white-text solo define combinaciones para estos colores.
BLANCO_COMPATIBLES = {
    "oceano", "sakura", "volcan", "galaxia", "bosque",
    "desierto", "aurora", "menta", "carbon", "cyber",
}


def partir(texto):
    """Devuelve (lineas_yaml, cola) o (None, None) si no hay frontmatter."""
    lineas = texto.split("\n")
    if not lineas or lineas[0].strip() != "---":
        return None, None
    for i in range(1, len(lineas)):
        if lineas[i].strip() == "---":
            return lineas[1:i], lineas[i:]
    return None, None


def leer_clases(yaml):
    """Extrae las clases de cssclasses, en lista o en línea."""
    for i, linea in enumerate(yaml):
        if not linea.startswith("cssclasses:"):
            continue
        resto = linea.split(":", 1)[1].strip()
        if resto.startswith("["):
            dentro = resto.strip("[]")
            return [c.strip().strip("'\"") for c in dentro.split(",") if c.strip()]
        clases = []
        for s in yaml[i + 1:]:
            if not s.startswith((" ", "\t")):
                break
            s = s.strip()
            if s.startswith("- "):
                clases.append(s[2:].strip().strip("'\""))
        return clases
    return None


def escribir_clases(yaml, clases):
    """Reescribe el bloque cssclasses conservando el resto del YAML."""
    salida = []
    i = 0
    while i < len(yaml):
        if yaml[i].startswith("cssclasses:"):
            salida.append("cssclasses:")
            salida += ["  - " + c for c in clases]
            i += 1
            while i < len(yaml) and yaml[i].startswith((" ", "\t")) and yaml[i].strip():
                i += 1
            continue
        salida.append(yaml[i])
        i += 1
    return salida


def aplicar(nota, modo, respaldo):
    texto = nota.read_text()
    yaml, cola = partir(texto)
    if yaml is None:
        print("sin frontmatter: se exporta tal cual")
        return

    clases = leer_clases(yaml)
    if clases is None:
        print("sin cssclasses: se exporta tal cual")
        return
    if "daily" not in clases:
        print("sin daily: se exporta tal cual")
        return

    original = list(clases)
    if modo == "sin-tema":
        clases = [c for c in clases if c not in COLORES and c not in {"pdf-white-text", "impresion"}]
        clases.append("impresion")
    elif modo == "tema":
        if "pdf-white-text" in clases:
            print("ya tenía pdf-white-text: no se toca")
            return
        clases.append("pdf-white-text")
    else:
        sys.exit("modo desconocido: " + modo)

    if clases == original:
        print("sin cambios en cssclasses")
        return

    color = next((c for c in original if c in COLORES), None)
    if modo == "tema" and color and color not in BLANCO_COMPATIBLES:
        print("aviso: %s no tiene variante de texto claro; puede salir ilegible" % color)

    respaldo.write_text(texto)
    nota.write_text("\n".join(["---"] + escribir_clases(yaml, clases) + cola))
    print("clases para el PDF: " + ", ".join(clases))


def main():
    if len(sys.argv) < 4:
        sys.exit("uso: oexport-css.py apply <nota.md> <tema|sin-tema> <respaldo> | restore <nota.md> <respaldo>")

    accion = sys.argv[1]
    nota = Path(sys.argv[2])

    if accion == "restore":
        if Path(sys.argv[3]).exists():
            shutil.copyfile(Path(sys.argv[3]), nota)
            print("frontmatter restaurado")
        else:
            print("sin respaldo: nada que restaurar")
        return

    if accion != "apply":
        sys.exit("accion desconocida: " + accion)
    if len(sys.argv) != 5:
        sys.exit("uso: oexport-css.py apply <nota.md> <tema|sin-tema> <respaldo>")
    aplicar(nota, sys.argv[3], Path(sys.argv[4]))


if __name__ == "__main__":
    main()
