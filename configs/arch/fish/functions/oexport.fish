function __oexport_cdp --description "Ejecuta JavaScript en Obsidian vía CDP (uso interno)"
    set -l expr $argv[1]
    set -l params (python3 -c '
import json, sys
sys.stdout.write(json.dumps({
    "expression": sys.argv[-1],
    "returnByValue": True,
    "awaitPromise": True,
}, ensure_ascii=False))
' -- $expr)

    obsidian dev:cdp method=Runtime.evaluate params="$params" | python3 -c '
import json, sys
raw = sys.stdin.read()
try:
    d = json.loads(raw)
except Exception:
    sys.exit("respuesta no válida de Obsidian")
if "exceptionDetails" in d:
    e = d["exceptionDetails"].get("exception", {})
    sys.exit(e.get("description", "error en el renderer"))
print(d.get("result", {}).get("value", ""))
'
end

function oexport --description "Exporta una nota de Obsidian a PDF con Better Export PDF"
    set -l nota
    set -l destino
    set -l modo tema
    for arg in $argv
        switch $arg
            case --sin-tema
                set modo sin-tema
            case '-*'
                echo "oexport: opción desconocida $arg" >&2
                return 1
            case '*'
                if test -z "$nota"
                    set nota $arg
                else if test -z "$destino"
                    set destino $arg
                end
        end
    end

    set -l out_dir $HOME/Documentos
    if set -q OB_EXPORT_DIR
        set out_dir $OB_EXPORT_DIR
    end

    pgrep -f 'obsidian/app.asar' >/dev/null
    or begin
        echo "oexport: Obsidian no está abierto." >&2
        return 1
    end

    command -q python3
    or begin
        echo "oexport: falta python3." >&2
        return 1
    end

    mkdir -p $out_dir
    set -l helper $HOME/.config/fish/functions/oexport-helper.js
    set -g __oe_css_helper $HOME/.config/fish/functions/oexport-css.py
    set -g __oe_note ""
    set -g __oe_backup (mktemp -u)

    function __oexport_cleanup
        if test -n "$__oe_note"; and test -f "$__oe_backup"
            python3 $__oe_css_helper restore $__oe_note $__oe_backup >/dev/null 2>&1
            rm -f $__oe_backup
        end
        set -e __oe_note
        set -e __oe_backup
        __oexport_cdp "window.__obx && window.__obx.restore()" >/dev/null 2>&1
        __oexport_cdp "window.__obx && window.__obx.close()" >/dev/null 2>&1
    end

    function __oexport_die
        __oexport_cleanup
        echo "oexport: $argv[1]" >&2
    end

    __oexport_cdp "eval(require('fs').readFileSync('$helper','utf8'))" >/dev/null
    or begin
        __oexport_die "no pude cargar el helper en Obsidian"
        return 1
    end

    set -l note_expr "window.__obx.note('')"
    if test -n "$nota"
        set -l q (python3 -c 'import json,sys; print(json.dumps(sys.argv[-1]))' -- $nota)
        set note_expr "window.__obx.note($q)"
    end

    set -l note_path (__oexport_cdp $note_expr)
    if test -z "$note_path"
        __oexport_die "no encontré la nota: "(test -n "$nota"; and echo $nota; or echo "activa")
        return 1
    end

    set -l out_pdf
    if test -n "$destino"
        if string match -q '/*' -- $destino
            set out_pdf $destino
        else
            set out_pdf $out_dir/$destino
        end
    else
        set out_pdf $out_dir/(basename $note_path .md).pdf
    end
    string match -q '*.pdf' -- $out_pdf
    or set out_pdf "$out_pdf.pdf"
    mkdir -p (dirname $out_pdf)

    echo "nota:  $note_path"
    echo "pdf:   $out_pdf"

    # Ajusta las cssclasses antes de exportar; se restauran al terminar.
    set -g __oe_note (__oexport_cdp "app.vault.adapter.getFullPath('$note_path')")
    if test -z "$__oe_note"
        __oexport_die "no pude resolver la ruta absoluta de la nota"
        return 1
    end
    python3 $__oe_css_helper apply $__oe_note $modo $__oe_backup 2>&1 | sed 's/^/clase: /'

    set -l qpath (python3 -c 'import json,sys; print(json.dumps(sys.argv[-1]))' -- $note_path)
    set -l opened (__oexport_cdp "window.__obx.open($qpath)")
    if test "$opened" != ok
        __oexport_die "no pude abrir la nota"
        return 1
    end
    sleep 0.6

    # Espera a que Obsidian aplique la clase nueva antes de exportar.
    set -l clase pdf-white-text
    if test $modo = sin-tema
        set clase impresion
    end
    for i in (seq 1 20)
        set -l aplicada (__oexport_cdp "document.querySelector('.markdown-preview-view.$clase, .markdown-source-view.$clase') ? 'ok' : ''")
        test "$aplicada" = ok
        and break
        sleep 0.3
    end

    __oexport_cdp "window.__obx.cmd('better-export-pdf:export-current-file-to-pdf')" >/dev/null
    or begin
        __oexport_die "no pude lanzar Better Export PDF"
        return 1
    end

    set -l modal 0
    for i in (seq 1 40)
        set modal (__oexport_cdp "window.__obx.modal()")
        test "$modal" = 1
        and break
        sleep 0.5
    end
    if test "$modal" -lt 1
        __oexport_die "no se abrió el diálogo de exportación"
        return 1
    end

    set -l qout (python3 -c 'import json,sys; print(json.dumps(sys.argv[-1]))' -- $out_pdf)
    __oexport_cdp "window.__obx.patch($qout)" >/dev/null
    or begin
        __oexport_die "no pude fijar la ruta de salida"
        return 1
    end

    rm -f $out_pdf
    set -l clicked (__oexport_cdp "window.__obx.expo()")
    if test "$clicked" != clicked
        __oexport_die "no encontré el botón Export"
        return 1
    end

    set -l last 0
    for i in (seq 1 180)
        if test -s "$out_pdf"
            set -l now (stat -c %s $out_pdf 2>/dev/null; or echo 0)
            if test "$now" = "$last"
                break
            end
            set last $now
        end
        sleep 1
    end

    if not test -s "$out_pdf"
        __oexport_die "el PDF no se generó"
        return 1
    end

    # El PDF debe tener texto real; una captura de la ventana pasa el tamaño.
    if command -q pdftotext
        set -l palabras (pdftotext $out_pdf - 2>/dev/null | wc -w)
        if test $palabras -lt 3
            __oexport_die "el PDF salió sin texto: se imprimió la ventana, no la nota"
            return 1
        end
    end

    __oexport_cleanup
    echo "listo: $out_pdf ("(du -h $out_pdf | cut -f1)")"
end
