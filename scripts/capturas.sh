#!/usr/bin/env bash
# Qué pantallas tiene que comparar un cambio con su maqueta, y con qué captura.
#
# Las de sus `- Maqueta:` y las aprobadas que toca: las de un cambio archivado cuya vista, o un
# componente que esa vista usa, entrega este (`pares_del_cambio`, en `lib-kit.sh`). Cada par se
# empareja con la captura de `CAPTURAS` que se llama como su maqueta y que hizo esta verificación:
# posterior al `empezado:` de la firma. El juicio sobre el par no es de aquí: es del revisor visual.
#
# Uso:  capturas.sh <cambio>             una línea por par: `par`, `sin captura`, `vieja` o
#                                        `ambigua`, y lo que no se puede comparar. Solo lee
#       capturas.sh --comparada <cambio> BLOQUEA|AVISA|COMO-LA-MAQUETA
#                                        anota `- Ronda N del visual: <VEREDICTO> · diff <huella>`
#       capturas.sh --sin-comparar <cambio>
#                                        imprime `- Sin comparar al cerrar: …`, o nada. Solo lee
#
# Sale con 0 si lo hizo; con 1 si no hay firma válida para este árbol, y entonces ni da pares ni anota;
# con 2 si la orden está mal; con 3 si no pudo mirar, sin git o sin `CAPTURAS` en `kit.conf`.
#
# LÍMITES DECLARADOS:
#   - Empareja por el nombre del fichero: una captura con otro nombre no se encuentra, y dos con el
#     mismo dentro de `CAPTURAS` dan `ambigua`.
#   - La fecha tiene la precisión de un segundo: una captura del segundo en que empezó la
#     verificación cuenta como suya.
#   - Qué pantallas toca un cambio lo dice el texto, con los límites de `pantallas_tocadas`: un
#     símbolo citado en un comentario cuenta, y un fichero de la feature fuera de `- Vista:` no se sigue.
#   - No mira la imagen: `par` dice que hay qué comparar, no que se parezcan.
#   - Carga `kit.conf` para leer `CAPTURAS` y `COMPONENTES`, y cargarlo ejecuta código del repositorio.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git: no se puede mirar." >&2; exit 3; }
cd "$RAIZ" || exit 3

uso() {
    echo "❌ $1" >&2
    echo "   capturas.sh <cambio> | --comparada <cambio> BLOQUEA|AVISA|COMO-LA-MAQUETA | --sin-comparar <cambio>" >&2
    exit 2
}
MODO=lista; CAMBIO=""; VEREDICTO=""
case "${1:-}" in
    --comparada)   MODO=comparada; CAMBIO="${2:-}"; VEREDICTO="${3:-}" ;;
    --sin-comparar) MODO=sin; CAMBIO="${2:-}" ;;
    ""|-*)         uso "falta el cambio, o la opción «${1:-}» no existe." ;;
    *)             CAMBIO="$1" ;;
esac
CAMBIO="${CAMBIO%/}"
[ -n "$CAMBIO" ] && [ -f "$CAMBIO/proposal.md" ] || uso "«${CAMBIO}» no es un cambio: no tiene proposal.md."

# La ronda la escribe un script, como la del revisor: así el formato no depende de quien la copie.
if [ "$MODO" = comparada ]; then
    case "$VEREDICTO" in
        BLOQUEA|AVISA|COMO-LA-MAQUETA) ;;
        *) uso "el veredicto del visual es BLOQUEA, AVISA o COMO-LA-MAQUETA, no «${VEREDICTO}». No se anota nada." ;;
    esac
    [ -n "$(valor_kitconf CAPTURAS '')" ] || { echo "ℹ️  el proyecto no declara CAPTURAS en kit.conf: no hay comparación que anotar."; exit 3; }
    firma_vigente
    [ -n "$FIRMA8" ] || { echo "❌ no hay firma válida para este árbol: verifica antes de comparar. No se anota nada."; exit 1; }
    ronda_visual "$CAMBIO"
    F="$(fichero_rondas "$CAMBIO")"
    L="- Ronda $((VIS_N + 1)) del visual: $VEREDICTO · diff $FIRMA8"
    anota "$F" "$L"
    echo "📝 anotado en $F: $L"
    exit 0
fi

# Por la salida solo va la línea: el juez la copia tal cual, y sin `CAPTURAS` no tiene nada que copiar.
if [ "$MODO" = sin ]; then
    sin_comparar "$CAMBIO"
    [ $? -eq 3 ] && { echo "ℹ️  el proyecto no declara CAPTURAS en kit.conf: no hay nada que comparar." >&2; exit 3; }
    exit 0
fi

CAPTURAS="$(valor_kitconf CAPTURAS '')"
[ -n "$CAPTURAS" ] || { echo "ℹ️  el proyecto no declara CAPTURAS en kit.conf: no hay capturas que emparejar."; exit 3; }
firma_vigente
[ -n "$FIRMA8" ] || { echo "❌ no hay firma válida para este árbol: verifica antes de comparar (/kit-verifica). No se dan pares."; exit 1; }
[ -n "$FIRMA_EMPEZADO" ] || { echo "❌ la firma no dice cuándo empezó: es de antes de «empezado:». Vuelve a verificar."; exit 1; }

# La fecha se compara con `find ! -newer` contra un fichero con la de `empezado:`, que está en UTC:
# así no hay aritmética de fechas, que no es la misma en macOS que en Linux.
REF="$(mktemp)" || exit 3
trap 'rm -f "$REF"' EXIT
T="$(printf '%s' "$FIRMA_EMPEZADO" | sed -nE 's/^([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})Z$/\1\2\3\4\5.\6/p')"
[ -n "$T" ] && TZ=UTC0 touch -t "$T" "$REF" \
    || { echo "❌ no entiendo el «empezado: ${FIRMA_EMPEZADO}» de la firma: vuelve a verificar."; exit 3; }

# shellcheck disable=SC2086  # varias rutas, y con comodines, como `FUENTES`
CARPETAS="$(for d in $CAPTURAS; do d="$(printf '%s\n' "${d%/}" | limpia_ruta)"; [ -d "$d" ] && printf '%s\n' "$d"; done)"
TODAS=""; VIEJAS=""
if [ -n "$CARPETAS" ]; then
    TODAS="$(while IFS= read -r d; do find "$d" -type f; done <<< "$CARPETAS" | LC_ALL=C sort -u)"
    VIEJAS="$(while IFS= read -r d; do find "$d" -type f ! -newer "$REF"; done <<< "$CARPETAS" | LC_ALL=C sort -u)"
fi

PARES="$(pares_del_cambio "$CAMBIO")"
echo "diff $FIRMA8 · empezado $FIRMA_EMPEZADO"
if [ -z "$PARES" ]; then
    echo "nada que comparar: el cambio no cita maquetas ni toca ninguna pantalla aprobada."
    exit 0
fi
{ printf '%s\n' "$TODAS" | sed "s/^/T$US/"
  printf '%s\n' "$VIEJAS" | sed "s/^/O$US/"
  printf '%s\n' "$PARES" | sed "s/^/P$US/"
} | awk -F"$US" '
    $1 == "T" && $2 != "" { n = split($2, r, "/"); b = r[n]; cap[b] = (b in cap ? cap[b] ", " : "") $2; num[b]++; next }
    $1 == "O" && $2 != "" { vieja[$2] = 1; next }
    $1 != "P" { next }
    $2 == "par" {
        n = split($5, r, "/"); b = r[n]; o = ($6 != "" ? " · " $6 : "")
        if (!(b in num))       print "sin captura · " $3 " · " $4 " · " $5 o
        else if (num[b] > 1)   print "ambigua · " $3 " · " $4 " · " $5 " · " cap[b] o
        else if (cap[b] in vieja) print "vieja · " $3 " · " $4 " · " $5 " · " cap[b] o
        else                   print "par · " $3 " · " $4 " · " $5 " · " cap[b] o
        next }
    $2 == "no-aplica"   { print "no aplica · " $3 " · " $4 " · " $5; next }
    $2 == "falta-vista" { print "sin vista · " $3 " · le falta su «- Vista: " $3 " · <fichero>»: sin ella, los cambios siguientes no sabrán si la tocan"; next }
    $2 == "vista-rota"  { print "vista rota · " $3 " · " $4 " no existe"; next }
    $2 == "sin-vista"   { print "sin vista · " $3 " · aprobada en " $4 " sin «- Vista:»: no se sabe si este cambio la toca" }'
exit 0
