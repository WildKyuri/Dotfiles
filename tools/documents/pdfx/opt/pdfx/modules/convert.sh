convertirPDF() { require img2pdf; new_pdf output; run_pdf img2pdf -o "$finalName" "$@"; }
