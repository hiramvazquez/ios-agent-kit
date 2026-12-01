#!/usr/bin/env bash
# /kit-ciclo: ¿qué toca ahora en la serie de PRDs? Decide UN paso, leyendo solo el disco.
#
# El ciclo resuelve una carpeta de PRDs uno a uno, y lo que lo hace sobrevivir a una sesión
# larga es que nada se recuerda: el paso siguiente sale de los PRDs, de los cambios activos y
# archivados y de sus acuerdos. El agente obedece la primera línea de la salida.
#
# Uso:  ciclo.sh                       el paso siguiente
#       ciclo.sh --aparcar <cambio>    los dos comandos que aparcan ese cambio, sin ejecutarlos
#
# Primera línea, la acción:
#   propone <prd>        un PRD sin ningún cambio que lo cite
#   revisa-árbol         hay código sin commitear y ningún cambio en curso: no se empieza nada
#   audita <prd>…        PRDs resueltos sin `- Auditado:`: una sola auditoría los cubre a todos
#   espera-auditoría <prd>…  la auditoría de esos PRDs dio algún hallazgo alto y el owner no la ha visto
#   espera-aprobación    hay cambios sin aprobar y ninguno aprobado que aplicar
#   aplica <cambio>      el cambio en curso o, si no hay, el primer aprobado que se pueda aplicar
#   terminado            no queda nada que hacer sin el owner
# Debajo, el contexto: los que esperan aprobación, los aparcados y por qué, los bloqueados por
# una dependencia y los cambios activos que no son de ningún PRD.
#
# El orden, de una sola vez aquí (diseño §2 del cambio que lo introdujo, y spec `ciclo-de-prds`):
#   1. un cambio en curso —aprobado, sin aparcar, con `- En curso:` o alguna tarea cerrada— sigue;
#   1b. si no, con cambios sin commitear en lo que es código (fuera de NO_CODIGO), se revisa el árbol;
#   1c. si no, se auditan los PRDs resueltos sin `- Auditado:`;
#   1d. si no, con algún PRD auditado con altos y sin la línea del owner, se espera al owner;
#   2. si no, se propone el primer PRD sin cambio, en orden natural de nombre;
#   3. si no, se aplica el primer cambio aprobado, sin aparcar y con sus dependencias resueltas;
#   4. si no, con cambios sin aprobar, se espera al owner;
#   5. si no, terminado.
#
# Las marcas que lee, todas líneas de texto:
#   - PRD: <ruta>                          en el `proposal.md` de un cambio: de qué PRD es
#   - Aprobado por el owner: AAAA-MM-DD    en el `proposal.md`: se puede aplicar
#   - En curso: AAAA-MM-DD                 donde van las rondas (`fichero_rondas`): empezado
#   - Aparcado: <motivo>                   donde van las rondas (`fichero_rondas`): no se aplica
#   Depende de: <ruta>[, <ruta>…]          en el PRD: no se aplica hasta que esos estén resueltos
#   - Auditado: AAAA-MM-DD · N hallazgos, A altos   en el PRD: ya auditado, con A altos
#   - Auditoría vista por el owner: AAAA-MM-DD      en el PRD: el owner ha visto esos altos
# Un PRD está resuelto cuando tiene algún cambio y todos los suyos están archivados.
#
# SOLO LEE, como `estado.sh`: no toca el árbol ni crea `.agent-kit/`; los comandos de
# `--aparcar` los imprime, no los ejecuta. Sale con 0 siempre que haya podido mirar; fuera de un
# repositorio git, o con un `PRDS` que no sea una carpeta dentro de él, con 1.
#
# LÍMITES DECLARADOS:
#   - Carga `kit.conf` para leer `PRDS`, y cargarlo ejecuta código del repositorio.
#   - Todo `.md` de `PRDS` es un PRD, y solo su primer nivel: un `README.md` ahí cuenta como uno.
#   - Las marcas son texto: nada técnico impide escribir la de aprobación sin el owner, ni la de
#     auditado sin auditar, y una marca con otro formato no se lee. Una `- Auditado:` cuyos altos
#     no se leen cuenta como con altos: que la mire el owner.
#   - `audita` y `espera-auditoría` separan los PRDs con espacios: un PRD con espacios en el
#     nombre no se distingue.
#   - De un cambio se lee su primera línea `- PRD:`; un cambio que cite dos PRDs cuenta para el
#     primero.
set -uo pipefail
export GIT_OPTIONAL_LOCKS=0

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

# Se comprueba la RESOLUCIÓN, no el `cd`: `cd ""` devuelve 0 en bash (spec `raiz-de-trabajo`).
RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git"; exit 1; }
cd "$RAIZ" || exit 1

PRDS="$(valor_kitconf PRDS docs/prd)"
PRDS="${PRDS#./}"; PRDS="${PRDS%/}"
# La carpeta de PRDs entra en la lista de abajo, y con la raíz esa lista lo excluiría todo: ni
# habría árbol sucio ni el stash de aparcar guardaría nada.
case "$PRDS" in
    ""|.|/*|*..*|*"'"*) echo "❌ PRDS=«${PRDS}» en kit.conf: tiene que ser una carpeta dentro del repositorio, no su raíz"; exit 1 ;;
esac

# Lo que no es código, en UN sitio: ni ensucia el árbol ni va al stash de aparcar. El acuerdo, el
# estado del kit y de Claude Code, y los PRDs, que el owner deja sin commitear.
NO_CODIGO=(openspec .agent-kit .claude "$PRDS")
CODIGO=(':(top)'); NO_CODIGO_TOP=()
for r in "${NO_CODIGO[@]}"; do CODIGO+=(":(top,exclude)$r"); NO_CODIGO_TOP+=(":(top)$r"); done

# Aparcar: primero se saca del índice lo stageado en lo que no es código —si no, viaja en el
# índice del stash y el `pop` lo reaplica; no toca el disco—, y después se guarda el resto.
if [ "${1:-}" = "--aparcar" ]; then
    [ -n "${2:-}" ] || { echo "uso: ciclo.sh --aparcar openspec/changes/<cambio>"; exit 1; }
    printf 'git reset -q --'; printf " '%s'" "${NO_CODIGO_TOP[@]}"; printf '\n'
    printf "git stash push --include-untracked -m 'kit-ciclo aparcado: %s' --" "${2%/}"
    printf " '%s'" "${CODIGO[@]}"; printf '\n'
    exit 0
fi

T=$'\t'

# Una ruta escrita a mano en una marca, como la compara el ciclo: sin espacios, comillas ni
# acentos graves alrededor, sin `./` delante, y la de dentro si es un enlace markdown.
limpia_ruta() {
    sed -E "s/^[[:space:]]+//; s/[[:space:]]+\$//; s/^\[[^]]*\]\(([^)]*)\)\$/\1/
            s/^[\`\"']+//; s/[\`\"']+\$//; s|^\./||"
}
# De qué PRD es un cambio: su primera línea `- PRD:`.
prd_de() {
    [ -f "$1/proposal.md" ] || return 0
    sed -nE 's/^- PRD:[[:space:]]*//p' "$1/proposal.md" | head -1 | limpia_ruta
}
aprobado() { grep -qE '^- Aprobado por el owner: [0-9]{4}-[0-9]{2}-[0-9]{2}' "$1/proposal.md" 2>/dev/null; }
# La escribe `/kit-ciclo` al empezar a aplicar, antes de tocar nada: un paso cortado antes de
# cerrar la primera tarea sigue siendo de este cambio.
empezado() { grep -qE '^- En curso: [0-9]{4}-[0-9]{2}-[0-9]{2}' "$(fichero_rondas "$1")" 2>/dev/null; }
# El motivo del aparcado, o «(sin motivo)» si la línea está vacía; nada si no está aparcado. Se
# mira donde van las rondas Y en el `proposal.md`: el owner puede escribirla junto a la aprobación.
aparcado() {
    local l
    l="$(cat "$1/proposal.md" "$(fichero_rondas "$1")" 2>/dev/null | grep -E '^- Aparcado:' | tail -1)"
    [ -n "$l" ] || return 0
    l="$(printf '%s' "$l" | sed -E 's/^- Aparcado:[[:space:]]*//')"
    printf '%s' "${l:-(sin motivo)}"
}

# MAPA: una línea por cambio que cita un PRD — `prd <TAB> cambio <TAB> activo|archivado`. Los
# activos, de `cambio_activo`: qué es un cambio activo se decide en `lib-kit.sh`.
cambio_activo
MAPA=""; FUERA=""
while IFS= read -r c; do
    [ -n "$c" ] || continue
    p="$(prd_de "$c")"
    case "$c" in openspec/changes/archive/*) e=archivado ;; *) e=activo ;; esac
    if [ -n "$p" ]; then
        MAPA="${MAPA}${p}${T}${c}${T}${e}"$'\n'
    elif [ "$e" = activo ]; then
        FUERA="${FUERA}   ${c}"$'\n'
    fi
done < <( { printf '%s' "$ACTIVOS"
            find openspec/changes/archive -mindepth 1 -maxdepth 1 -type d 2>/dev/null; } | LC_ALL=C sort)

# cambios_de <prd> [estado] — los cambios de ese PRD, uno por línea, en orden de nombre.
cambios_de() {
    printf '%s' "$MAPA" | awk -F"$T" -v p="$1" -v e="${2:-}" '$1==p && (e=="" || $3==e) { print $2 }'
}
resuelto() {
    [ -n "$(cambios_de "$1")" ] && [ -z "$(cambios_de "$1" activo)" ]
}
# Las marcas de la auditoría, en el propio PRD, como `Depende de:` (spec `ciclo-de-prds`).
auditado() { grep -qE '^- Auditado:' "$1" 2>/dev/null; }
# Los altos de su última `- Auditado:`, o nada si no se leen.
altos_de() {
    grep -E '^- Auditado:' "$1" 2>/dev/null | tail -1 \
        | sed -nE 's/^.*[^0-9]([0-9]+) altos?([^[:alpha:]].*)?$/\1/p'
}
vista_por_el_owner() {
    grep -qE '^- Auditoría vista por el owner: [0-9]{4}-[0-9]{2}-[0-9]{2}' "$1" 2>/dev/null
}
# Las dependencias de un PRD que todavía no están resueltas, una por línea.
deps_pendientes() {
    [ -f "$1" ] || return 0
    sed -nE 's/^(- )?Depende de:[[:space:]]*(.*)$/\2/p' "$1" | tr ',' '\n' | limpia_ruta \
        | while IFS= read -r d; do
            [ -n "$d" ] || continue
            resuelto "$d" || printf '%s\n' "$d"
        done
}

LISTA_PRDS=""
[ -d "$PRDS" ] && LISTA_PRDS="$(find "$PRDS" -mindepth 1 -maxdepth 1 -type f -name '*.md' 2>/dev/null \
                                | sed 's|^\./||' | sort -V)"

# Un cambio en curso se busca entre TODOS los activos que citan un PRD, esté o no en `PRDS`: si
# su PRD se renombró, el cambio sigue a medias y tiene que terminarse antes que ningún otro.
EN_CURSO=""; DESCONOCIDOS=""
while IFS="$T" read -r p c e; do
    [ "$e" = activo ] || continue
    printf '%s\n' "$LISTA_PRDS" | grep -qxF -- "$p" \
        || DESCONOCIDOS="${DESCONOCIDOS}   ${c} — cita «${p}», que no está en «${PRDS}»"$'\n'
    aprobado "$c" || continue
    [ -z "$(aparcado "$c")" ] || continue
    [ -z "$EN_CURSO" ] || continue
    recuento_tareas "$c"
    if empezado "$c" || { [ -n "$TAREAS_HECHAS" ] && [ "$TAREAS_HECHAS" -gt 0 ]; }; then EN_CURSO="$c"; fi
done < <(printf '%s' "$MAPA")

# Sin cambio en curso, lo que es código tiene que estar limpio: lo sucio es lo que deja un paso
# cortado entre archivar y commitear, y empezar otro encima lo mezclaría.
SUCIO="$(git -c core.quotePath=false --no-literal-pathspecs status --porcelain --untracked-files=all -- \
         "${CODIGO[@]}" 2>/dev/null)"

# Un recorrido por los PRDs en orden, que clasifica cada cambio activo suyo.
PRIMER_SIN_CAMBIO=""; PRIMER_APLICABLE=""
ESPERAN=""; APARCADOS=""; BLOQUEADOS=""; SIN_AUDITAR=""; SIN_VER=""
while IFS= read -r prd; do
    [ -n "$prd" ] || continue
    if [ -z "$(cambios_de "$prd")" ]; then
        [ -z "$PRIMER_SIN_CAMBIO" ] && PRIMER_SIN_CAMBIO="$prd"
        continue
    fi
    if resuelto "$prd"; then
        if ! auditado "$prd"; then
            SIN_AUDITAR="${SIN_AUDITAR} ${prd}"
        else
            a="$(altos_de "$prd")"
            { [ -z "$a" ] || [ "$a" -gt 0 ]; } && ! vista_por_el_owner "$prd" && SIN_VER="${SIN_VER} ${prd}"
        fi
    fi
    PEND="$(deps_pendientes "$prd")"
    while IFS= read -r c; do
        [ -n "$c" ] || continue
        if ! aprobado "$c"; then
            ESPERAN="${ESPERAN}   ${c}  (${prd})"$'\n'; continue
        fi
        MOTIVO="$(aparcado "$c")"
        if [ -n "$MOTIVO" ]; then
            APARCADOS="${APARCADOS}   ${c} — ${MOTIVO}"$'\n'; continue
        fi
        [ "$c" = "$EN_CURSO" ] && continue
        if [ -n "$PEND" ]; then
            BLOQUEADOS="${BLOQUEADOS}   ${c} — espera a: $(printf '%s' "$PEND" | tr '\n' ' ')"$'\n'; continue
        fi
        [ -z "$PRIMER_APLICABLE" ] && PRIMER_APLICABLE="$c"
    done < <(cambios_de "$prd" activo)
done < <(printf '%s\n' "$LISTA_PRDS")

if [ -n "$EN_CURSO" ]; then
    echo "aplica $EN_CURSO"
    echo "   (en curso: ya empezado; se termina antes de empezar otro)"
elif [ -n "$SUCIO" ]; then
    echo "revisa-árbol"
    l="$(printf '%s/, ' "${NO_CODIGO[@]}")"
    echo "   hay cambios sin commitear fuera de ${l%, } y ningún cambio en curso; no se empieza nada encima:"
    printf '%s\n' "$SUCIO" | sed 's/^/   /'
elif [ -n "$SIN_AUDITAR" ]; then
    echo "audita${SIN_AUDITAR}"
    echo "   (resueltos sin «- Auditado:»; una auditoría del repositorio los cubre a todos)"
elif [ -n "$SIN_VER" ]; then
    echo "espera-auditoría${SIN_VER}"
    echo "   (su auditoría dio algún hallazgo alto; sigue cuando el owner escriba «- Auditoría vista por el owner: AAAA-MM-DD» en cada uno)"
elif [ -n "$PRIMER_SIN_CAMBIO" ]; then
    echo "propone $PRIMER_SIN_CAMBIO"
elif [ -n "$PRIMER_APLICABLE" ]; then
    echo "aplica $PRIMER_APLICABLE"
elif [ -n "$ESPERAN" ]; then
    echo "espera-aprobación"
else
    echo "terminado"
fi

[ -z "$LISTA_PRDS" ] && echo "   no hay PRDs en «${PRDS}» (PRDS en kit.conf)"
[ -n "$ESPERAN" ]    && { echo "esperan aprobación del owner:"; printf '%s' "$ESPERAN"; }
[ -n "$APARCADOS" ]  && { echo "aparcados:"; printf '%s' "$APARCADOS"; }
[ -n "$BLOQUEADOS" ] && { echo "bloqueados por una dependencia:"; printf '%s' "$BLOQUEADOS"; }
[ -n "$FUERA" ]      && { echo "cambios activos fuera del ciclo (sin línea «- PRD:»):"; printf '%s' "$FUERA"; }
[ -n "$DESCONOCIDOS" ] && { echo "cambios activos con un PRD que no está en la carpeta:"; printf '%s' "$DESCONOCIDOS"; }
exit 0
