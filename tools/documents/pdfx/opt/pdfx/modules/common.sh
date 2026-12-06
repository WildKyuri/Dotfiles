die() { printf '\033[1;31m[!] %s\033[0m\n' "$*" >&2; exit 1; }
require() { command -v "$1" >/dev/null || die "Falta $1. Ejecuta instalar.sh"; }
one_input() { [[ $# == 1 ]] || die 'Esta operación requiere un solo PDF'; }
new_pdf() {
 finalName=${output:-$1}; finalName=${finalName%.pdf}.pdf
 finalName=$(realpath -m -- "$finalName")
 [[ ! -e $finalName && ! -L $finalName ]] || die "Ya existe: $finalName"
}
run_pdf() {
 local rc=0
 "$@" || rc=$?
 if [[ $rc == 0 ]]; then printf '\033[1;32m[+] Generado: %s\033[0m\n' "$finalName"; else printf '[!] Operación terminada con código %s\n' "$rc" >&2; fi
 return "$rc"
}
