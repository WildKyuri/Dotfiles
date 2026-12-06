helpPanel() {
 printf '\033[1;33m[+] PDFX — Herramientas PDF para terminal\033[0m\n'
 cat <<'HELP'
  pdfx -c [-o nombre] imágenes...       Convertir (output.pdf)
  pdfx -u [-o nombre] archivos...       Unir (merge.pdf)
  pdfx -e -r rango [-o nombre] PDF      Extraer (extract.pdf)
  pdfx -s [-o directorio] PDF           Separar páginas
  pdfx -b N [-o directorio] PDF         Dividir en bloques
  pdfx -i PDF                          Información
  pdfx -h                              Ayuda

  Rangos: 3-10, 3-z, 1,3,5, 1-3,6-8 (z = última página).
  Opciones antes de los archivos. -o admite nombre con o sin .pdf
  en operaciones de archivo único. No se sobrescriben resultados.
HELP
}
