unirPDF() {
  require qpdf
  (( $# >= 2 )) || die 'Se requieren al menos dos PDF'
  new_pdf merge
  run_pdf qpdf --empty --pages "$@" -- "$finalName"
}
