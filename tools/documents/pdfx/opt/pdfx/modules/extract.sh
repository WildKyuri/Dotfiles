extraerPDF() {
 require qpdf; one_input "$@"; [[ -n $range ]] || die 'Indica las páginas con -r'
 [[ $range =~ ^([1-9][0-9]*|z|r[1-9][0-9]*)(-([1-9][0-9]*|z|r[1-9][0-9]*))?(,([1-9][0-9]*|z|r[1-9][0-9]*)(-([1-9][0-9]*|z|r[1-9][0-9]*))?)*$ ]] || die 'Rango inválido'
 new_pdf extract; run_pdf qpdf "$1" --pages . "$range" -- "$finalName"
}
