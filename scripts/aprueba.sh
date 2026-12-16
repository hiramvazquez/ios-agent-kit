#!/usr/bin/env bash
# /kit-aprueba: escribe la aprobación del owner en el `proposal.md` de cada cambio nombrado.
#
# Uso:  aprueba.sh <cambio>…   cada uno por su nombre, su ruta (`openspec/changes/<nombre>`) o el
#                              principio de uno solo de los activos hasta un guion (`pedidos-2d`)
#
# Lo ejecuta Claude Code al cargar `/kit-aprueba`, que teclea el owner: el modelo no lo invoca por su
# cuenta ni escribe la línea. Añade `- Aprobado por el owner: AAAA-MM-DD · /kit-aprueba` al final
# del `proposal.md` y, si existe `openspec/ciclo.md`, una entrada `aprueba` por PRD, con la cabecera
# de `ciclo.sh --entrada`. `ciclo.sh` lee la línea como cualquier otra aprobación.
#
# Todo o nada: resuelve todos los nombres antes de escribir. Sin argumentos, o con uno que no es un
# cambio activo —no existe, está archivado o su principio casa con varios—, no escribe nada, dice
# cuál y por qué, lista los que esperan aprobación y sale con 1. Uno ya aprobado no se toca.
#
# LÍMITES DECLARADOS:
#   - La marca `· /kit-aprueba` no prueba quién escribió la línea: se puede escribir a mano.
#   - `disable-model-invocation` cede si el mensaje del owner nombra el comando como palabra: el
#     modelo puede invocarlo, con los argumentos que elija. Se lo prohíbe `/kit-ciclo`.
#   - Los argumentos los interpreta antes el shell de la inyección: las comillas agrupan, un comodín
#     se expande, y un `;` encadena otro comando, que pasa o no por su cuenta el chequeo de permisos
#     de Claude Code. Este script solo ve lo que le llega.
#   - No commitea: la aprobación va en el commit del paso siguiente.
set -uo pipefail
export GIT_OPTIONAL_LOCKS=0

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git"; exit 1; }
cd "$RAIZ" || exit 1
CH=openspec/changes
cambio_activo

# Los activos sin aprobar: lo que se puede aprobar, para cuando algo falla.
esperan() {
    local c n=0
    while IFS= read -r c; do
        if [ -z "$c" ] || [ ! -f "$c/proposal.md" ] || aprobado "$c"; then continue; fi
        [ "$n" -gt 0 ] || echo "esperan aprobación:"
        n=$((n + 1)); echo "   $c"
    done < <(printf '%s' "$ACTIVOS")
    [ "$n" -gt 0 ] || echo "ningún cambio activo espera aprobación."
}

# resuelve <argumento> — deja en RES la ruta del cambio activo que nombra, o en FALLO por qué no.
resuelve() {
    local a="${1%/}" n c f cands="" k=0
    RES=""; FALLO=""; a="${a#./}"
    case "$a" in
        "$CH"/archive/*) FALLO="está archivado"; return 1 ;;
        "$CH"/*) n="${a#"$CH"/}" ;;
        *) n="$a" ;;
    esac
    if ! [[ $n =~ ^[a-z0-9][a-z0-9-]*$ ]]; then FALLO="no es un nombre de cambio"; return 1; fi
    if [ "$n" != archive ] && [ -d "$CH/$n" ]; then RES="$CH/$n"; return 0; fi
    # Hasta un guion: `pedidos-2` no casa con `pedidos-2b-…`.
    while IFS= read -r c; do
        case "${c##*/}" in "$n"-*) cands="${cands} ${c##*/}"; k=$((k + 1)); RES="$c" ;; esac
    done < <(printf '%s' "$ACTIVOS")
    [ "$k" -eq 1 ] && return 0
    RES=""
    if [ "$k" -gt 1 ]; then FALLO="casa con varios:${cands}"; return 1; fi
    for f in "$CH"/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"$n" \
             "$CH"/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"$n"-*; do
        [ -e "$f" ] && { FALLO="está archivado"; return 1; }
    done
    FALLO="no es un cambio activo"; return 1
}

if [ "$#" -eq 0 ]; then
    echo "❌ no se aprueba nada: falta el cambio. Se teclea /kit-aprueba <cambio>…"
    esperan; exit 1
fi

A_ESCRIBIR=""; YA=""; MAL=""
for a in "$@"; do
    resuelve "$a"
    if [ -n "$RES" ] && [ ! -f "$RES/proposal.md" ]; then RES=""; FALLO="no tiene proposal.md"; fi
    if [ -z "$RES" ]; then MAL="${MAL}   «${a}» — ${FALLO}"$'\n'; continue; fi
    case $'\n'"${A_ESCRIBIR}${YA}" in *$'\n'"$RES"$'\n'*) continue ;; esac
    if aprobado "$RES"; then YA="${YA}${RES}"$'\n'; else A_ESCRIBIR="${A_ESCRIBIR}${RES}"$'\n'; fi
done

if [ -n "$MAL" ]; then
    echo "❌ no se aprueba ninguno de los nombrados: el owner nombró un conjunto, y estos fallan:"
    printf '%s' "$MAL"
    esperan; exit 1
fi

HOY="$(date '+%Y-%m-%d')"
while IFS= read -r c; do
    [ -n "$c" ] || continue
    anota "$c/proposal.md" "- Aprobado por el owner: $HOY · /kit-aprueba"
    echo "✅ aprobado: $c"
done < <(printf '%s' "$A_ESCRIBIR")
while IFS= read -r c; do
    [ -n "$c" ] || continue
    desde="$(sed -nE 's/^- Aprobado por el owner: ([0-9]{4}-[0-9]{2}-[0-9]{2}).*/\1/p' "$c/proposal.md" | head -1)"
    echo "= ya estaba aprobado desde el $desde, no se toca: $c"
done < <(printf '%s' "$YA")

# Una entrada por PRD, en el orden en que salen; los cambios sin `- PRD:`, en una «sin PRD».
B=openspec/ciclo.md
if [ -n "$A_ESCRIBIR" ] && [ -f "$B" ]; then
    VISTOS=""
    while IFS= read -r c; do
        [ -n "$c" ] || continue
        p="$(prd_de "$c")"; p="${p:-sin PRD}"
        case $'\n'"$VISTOS" in *$'\n'"$p"$'\n'*) ;; *) VISTOS="${VISTOS}${p}"$'\n' ;; esac
    done < <(printf '%s' "$A_ESCRIBIR")
    while IFS= read -r p; do
        [ -n "$p" ] || continue
        lista=""
        while IFS= read -r c; do
            [ -n "$c" ] || continue
            q="$(prd_de "$c")"
            [ "${q:-sin PRD}" = "$p" ] && lista="${lista:+$lista, }$c"
        done < <(printf '%s' "$A_ESCRIBIR")
        cab="$(bash "$DIR/ciclo.sh" --entrada aprueba "$p → $lista")" \
            || { echo "⚠ la bitácora no se escribe: $cab"; break; }
        [ -z "$(tail -c1 "$B")" ] || echo >> "$B"
        [ -z "$(tail -n1 "$B")" ] || echo >> "$B"
        printf '%s\n- resultado: aprobado por el owner con /kit-aprueba\n' "$cab" >> "$B"
        echo "📝 en la bitácora: $cab"
    done < <(printf '%s' "$VISTOS")
fi

echo "No se commitea aquí: la aprobación va en el commit del paso siguiente."
