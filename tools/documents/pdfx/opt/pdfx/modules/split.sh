dividirPDF() {
 require qpdf; one_input "$@"; [[ $block =~ ^[1-9][0-9]*$ ]] || die 'El tamaño del bloque debe ser un entero positivo'
 local dir name; name=${1##*/}; dir=$(realpath -m -- "${output:-${name%.pdf}-paginas}")
 # El directorio debe ser nuevo para evitar sobrescribir resultados.
 mkdir -- "$dir" || die "No se pudo crear el directorio nuevo: $dir"
 finalName=$dir; run_pdf qpdf --split-pages="$block" "$1" "$dir/pagina-%d.pdf"
}
