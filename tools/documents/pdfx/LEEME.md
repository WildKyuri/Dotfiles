# PDFX
Suite modular de PDF para terminal. Instalación automática de dependencias en Arch Linux.

## Instalación
`bash instalar.sh` (sin sudo; el instalador lo solicita cuando corresponde).

## Uso
`pdfx -h` muestra los comandos. Ejemplos:

- `pdfx -c -o documento *.jpg`
- `pdfx -u -o combinado *.pdf`
- `pdfx -e -r 3-z -o documento archivo.pdf`
- `pdfx -s -o paginas archivo.pdf`
- `pdfx -b 3 -o partes archivo.pdf`
- `pdfx -i archivo.pdf`

Los directorios de división deben ser nuevos. No se sobrescriben archivos existentes. QPDF puede emitir advertencias (código 3) incluso si genera archivos; revisa el resultado. Los archivos parciales de una operación fallida no se eliminan automáticamente. No se garantiza conservar todos los marcadores o metadatos al dividir.

Al unir, `-u` copia las páginas en el orden indicado. Conserva los enlaces de página del caso probado; los marcadores y metadatos globales de los PDF de entrada no se combinan.

## Desinstalación
`bash desinstalar.sh` conserva las dependencias y documentos generados.

## Dependencias
img2pdf, poppler (`pdfinfo`), qpdf.

## Cambios verificados

- **2026-12-05 — Unión:** `pdfunite` (Poppler 26.11.0) generaba referencias inválidas y dejaba incompleta una fuente incrustada al unir una portada de Canva con el reporte exportado por Better Export PDF. Los rótulos sobre fondo azul fallaban en nueve páginas. `-u` usa ahora QPDF, que ya era una dependencia.
- **Pruebas:** con QPDF 12.4.2, la unión de 19 páginas pasó `qpdf --check` sin avisos. Los píxeles y el texto extraído coincidieron con los originales, y se conservaron los 60 enlaces, incluidos los saltos del índice. También se probó la unión de tres entradas y el rechazo de una sola entrada, un archivo inválido y una salida existente.
- **Pendiente:** desplegar el módulo en `/opt/pdfx`; requiere autorización de `sudo`.
