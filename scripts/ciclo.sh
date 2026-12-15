#!/usr/bin/env bash
# /kit-ciclo: ¿qué toca ahora en la serie de PRDs? Decide UN paso, leyendo solo el disco.
#
# El ciclo resuelve una carpeta de PRDs uno a uno, y lo que lo hace sobrevivir a una sesión
# larga es que nada se recuerda: el paso siguiente sale de los PRDs, de los cambios activos y
# archivados y de sus acuerdos. El agente obedece la primera línea de la salida.
#
# Uso:  ciclo.sh                       el paso siguiente
#       ciclo.sh --aparcar <cambio>    los dos comandos que aparcan ese cambio, sin ejecutarlos
#       ciclo.sh --entrada <acción> [<resto>]   la cabecera de una entrada de la bitácora, con la
#                                      hora del reloj; con una acción que no está en ACCIONES, sale con 1
#
# Primera línea, la acción:
#   propone <prd>        un PRD sin ningún cambio que lo cite
#   revisa-árbol         hay código, o un archivado, sin commitear y ningún cambio en curso: no se
#                        empieza nada
#   cierra-auditoría <prd>…  una auditoría se cortó con algún arreglo ya propuesto y sin escribir su
#                        ronda: no se repite, se cierra. Debajo, `ronda <n> de <prd>`
#   audita <prd>…        PRDs que piden una ronda de auditoría (abajo): una sola los cubre a todos.
#                        Debajo, una línea por PRD: `ronda <n> de <prd>`, y ` · con tope` desde TOPE
#   espera-auditoría <prd>…  la última ronda de esos PRDs dio algún hallazgo alto y el owner no la ha visto
#   espera-aprobación    hay cambios sin aprobar y ninguno aprobado que aplicar
#   espera-owner <cambio>…  solo quedan cambios que esperan al owner: una prueba o una tarea suya
#   aplica <cambio>      el cambio en curso o, si no hay, el primer aprobado que se pueda aplicar.
#                        Con todas sus tareas hechas, debajo lo dice: queda cerrar y archivar
#   terminado            no queda nada que hacer sin el owner
# Debajo, el contexto: los que esperan aprobación, los que esperan al owner con sus tareas, los
# aparcados y por qué, los bloqueados —por una dependencia, o porque otro espera al owner— y los
# cambios activos que no son de ningún PRD. Y dos avisos con `⚠`, que no cambian el paso: el PRD de
# `propone` que repite secciones, y la última entrada de `openspec/ciclo.md` mal escrita. Las acciones
# de la bitácora, en ACCIONES.
#
# Un cambio espera al owner si está empezado, solo le quedan tareas del owner y alguna está sin
# contestar (spec `pendientes-del-owner`): no es el en curso ni se aplica, y mientras espera no se
# empieza otro cambio; proponer y auditar, sí.
#
# El orden, de una sola vez aquí (diseño §2 del cambio que lo introdujo, y spec `ciclo-de-prds`):
#   1. un cambio en curso —aprobado, sin aparcar, sin esperar al owner, con `- En curso:` o alguna
#      tarea cerrada— sigue;
#   1b. si no, con cambios sin commitear en lo que es código (fuera de NO_CODIGO) o en lo que deja
#       archivar (ARCHIVADO), se revisa el árbol;
#   1c. si no, con algún arreglo de una ronda que su PRD no tiene escrita, se cierra esa auditoría;
#   1d. si no, se auditan los PRDs que piden ronda;
#   1e. si no, con algún PRD, resuelto o no, cuya última ronda trajo altos y no lleva debajo la línea
#       del owner, se espera al owner;
#   2. si no, se propone el primer PRD sin cambio, en orden natural de nombre;
#   3. si no, se aplica el primer cambio aprobado, sin aparcar, con sus dependencias resueltas y
#      sin ninguno esperando al owner;
#   4. si no, con cambios sin aprobar, se espera al owner;
#   4b. si no, con cambios que esperan al owner, se le espera;
#   5. si no, terminado.
#
# Las marcas que lee, todas líneas de texto:
#   - PRD: <ruta>                          en el `proposal.md` de un cambio: de qué PRD es
#   - Aprobado por el owner: AAAA-MM-DD    en el `proposal.md`: se puede aplicar
#   - En curso: AAAA-MM-DD                 donde van las rondas (`fichero_rondas`): empezado
#   - Aparcado: <motivo>                   donde van las rondas (`fichero_rondas`): no se aplica
#   - [ ] N.M Owner[, en <dispositivo>]: …  en el `tasks.md`, con su `- Resultado:` debajo: lo que
#                                          espera del owner (formatos en `docs/FLUJO.md`)
#   Depende de: <ruta>[, <ruta>…]          en el PRD: no se aplica hasta que esos estén resueltos
#   - Corrige: ronda <n>                   en el `proposal.md` de un arreglo: la ronda de su PRD que corrige
#   - Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas   en el PRD: una ronda
#   - Auditoría vista por el owner: AAAA-MM-DD      en el PRD, debajo de la última ronda: vio sus altos
# Un PRD está resuelto cuando tiene algún cambio y todos los suyos están archivados.
#
# Las rondas (spec `ciclo-de-prds`): cada `- Auditado:` de un PRD es una, en el orden del fichero.
# Un PRD resuelto pide ronda si no tiene ninguna, o si tiene archivado un arreglo con
# `- Corrige: ronda R` de su última ronda R y el área sigue abierta. Una ronda es limpia con 0 altos
# y 0 medias, y dos limpias seguidas cierran el área. Desde la ronda TOPE (3), el arreglo de R solo
# pide la siguiente si R trajo algún alto o alguna etiquetada. Qué abre cada hallazgo, en /kit-audita.
# Un arreglo con `- Corrige: ronda N` y N por encima de las rondas escritas es una auditoría cortada
# entre proponer sus arreglos y escribir su `- Auditado:`: se cierra antes que nada más.
#
# SOLO LEE, como `estado.sh`: no toca el árbol ni crea `.agent-kit/`; los comandos de
# `--aparcar` y la cabecera de `--entrada` los imprime, no los ejecuta ni la escribe. Sale con 0
# siempre que haya podido mirar; fuera de un repositorio git, o con un `PRDS` que no sea una
# carpeta dentro de él, con 1.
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
#   - Un `- Corrige:` con otra ronda que la última, o en un cambio sin `- PRD:`, no pide ronda: el
#     cambio cuenta como uno más de su PRD, o como «fuera del ciclo».
#   - Una `- Auditado:` sin medias que se lean no es limpia; desde TOPE, una sin etiquetadas que se
#     lean cuenta como con ellas. La línea del owner solo cuenta debajo de la última ronda.
#   - La etiqueta de una MEDIA la pone el auditor; aquí solo se cuenta lo que dice la línea.
#   - Una auditoría cortada solo se ve si llegó a proponer algún arreglo y al PRD de sus arreglos
#     le falta la ronda, que /kit-ciclo escribe el último. Antes de eso, el PRD sigue resuelto y la
#     auditoría se repite; con ella, `cierra-auditoría` se fía de la entrada `audita` de la
#     bitácora, que se escribe la primera.
#   - Una tarea del owner escrita de otra forma cuenta como del agente: su cambio sigue en curso.
#   - Dos cambios empezados a la vez, que el ciclo ya no produce, siguen por orden de ruta, y el
#     código sin commitear se da por del primero.
#   - Una spec de `openspec/specs/` editada a mano y sin commitear para la serie como un archivado
#     cortado, hasta que se commitee.
#   - Un cambio aparcado después de esperar al owner deja su código commiteado: el siguiente se aplica
#     encima.
#   - De la bitácora solo mira las dos últimas líneas `## `, y compara horas como texto, en la zona
#     del reloj que las escribió: un cambio de zona o de horario puede dar un aviso falso.
#   - De un PRD solo mira si repite un `#` o un `##` fuera de un bloque entre tres acentos graves, y
#     solo el de `propone`: no ve texto repetido bajo títulos distintos.
set -uo pipefail
export GIT_OPTIONAL_LOCKS=0

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

# Las acciones de la bitácora, en un sitio: las de la primera línea. Las leen `--entrada` y el
# aviso de la última entrada.
ACCIONES=(propone revisa-árbol cierra-auditoría audita espera-auditoría espera-aprobación espera-owner aplica terminado)
es_accion() { local a; for a in "${ACCIONES[@]}"; do [ "$a" = "$1" ] && return 0; done; return 1; }

# La cabecera de una entrada, con la hora del reloj al escribirla y no la que recuerde el agente.
if [ "${1:-}" = "--entrada" ]; then
    es_accion "${2:-}" || { echo "❌ «${2:-}» no es una acción de la bitácora; son: ${ACCIONES[*]}"; exit 1; }
    printf '## %s · %s%s\n' "$(date '+%Y-%m-%d %H:%M')" "$2" "${3:+ · $3}"
    exit 0
fi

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
# Empezado, y solo le quedan tareas del owner con alguna sin contestar: un `[x]` suyo sin resultado
# también cuenta. Deja puestas las variables de `recuento_tareas` y de `tareas_del_owner`.
espera_owner() {
    recuento_tareas "$1"; tareas_del_owner "$1"
    [ "$OWNER_PENDIENTES" -gt 0 ] && [ $((TAREAS_TOTAL - TAREAS_HECHAS)) -eq "$OWNER_SIN_MARCAR" ] \
        && { empezado "$1" || [ "$TAREAS_HECHAS" -gt 0 ]; }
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
# Las marcas de la auditoría, en el propio PRD, como `Depende de:` (spec `ciclo-de-prds`). Cada
# `- Auditado:` es una ronda, en el orden del fichero: contar rondas es contar líneas.
TOPE=3
rondas() { local n; n="$(grep -cE '^- Auditado:' "$1" 2>/dev/null)"; printf '%s\n' "${n:-0}"; }
# ronda_n <prd> <n> — la línea de la ronda n, o nada.
ronda_n() { grep -E '^- Auditado:' "$1" 2>/dev/null | sed -n "${2}p"; }
# cifra <línea> <palabra> — el número que va delante de esa palabra, o nada si no se lee.
cifra() { printf '%s\n' "$1" | sed -nE "s/^.*[^0-9]([0-9]+) ${2}([^[:alpha:]].*)?\$/\1/p"; }
# «Sí» si la cifra no se lee: lo que no se lee cuenta como que lo hay.
con() { local n; n="$(cifra "$1" "$2")"; [ -z "$n" ] || [ "$n" -gt 0 ]; }
# Limpia: sin altos ni medias, las dos leídas.
limpia() { [ -n "$1" ] && ! con "$1" 'altos?' && ! con "$1" 'medias?'; }
# Altos de la última ronda que el owner no ha visto: su línea tiene que ir DEBAJO de esa ronda.
altos_sin_ver() {
    local r v
    r="$(grep -nE '^- Auditado:' "$1" 2>/dev/null | tail -1 | cut -d: -f1)"
    [ -n "$r" ] || return 1
    con "$(ronda_n "$1" "$(rondas "$1")")" 'altos?' || return 1
    v="$(grep -nE '^- Auditoría vista por el owner: [0-9]{4}-[0-9]{2}-[0-9]{2}' "$1" 2>/dev/null | tail -1 | cut -d: -f1)"
    [ -z "$v" ] || [ "$v" -lt "$r" ]
}
# corregidas <prd> [estado] — la ronda que dice el `- Corrige:` de cada cambio del PRD, una por línea.
corregidas() {
    local c
    while IFS= read -r c; do
        [ -n "$c" ] || continue
        sed -nE 's/^- Corrige:[[:space:]]*ronda[[:space:]]+([0-9]+)([^0-9].*)?$/\1/p' "$c/proposal.md" 2>/dev/null \
            | head -1
    done < <(cambios_de "$1" "${2:-}")
}
# corrige_ronda <prd> <r> — algún arreglo archivado del PRD lleva `- Corrige: ronda <r>`. Con `awk`,
# que lee hasta el final: un `grep -q` que corta antes rompe la tubería, y con pipefail fallaría.
corrige_ronda() { corregidas "$1" archivado | awk -v r="$2" '$1 == r { f = 1 } END { exit !f }'; }
# sin_cerrar <prd> — la ronda más alta que corrige algún arreglo del PRD, activo o archivado, si no
# está escrita; nada si todas lo están.
sin_cerrar() { corregidas "$1" | awk -v n="$(rondas "$1")" '$1 > n + 0 && $1 > m + 0 { m = $1 } END { if (m) print m }'; }
# pide_ronda <prd> — un PRD resuelto se audita sin ninguna ronda, o con un arreglo archivado de su
# última ronda R, el área abierta —sus dos últimas rondas no son las dos limpias— y, desde TOPE, si
# la ronda R trajo algún alto o alguna etiquetada.
pide_ronda() {
    local n ult
    resuelto "$1" || return 1
    n="$(rondas "$1")"
    [ "$n" -gt 0 ] || return 0
    corrige_ronda "$1" "$n" || return 1
    ult="$(ronda_n "$1" "$n")"
    [ "$n" -ge 2 ] && limpia "$ult" && limpia "$(ronda_n "$1" $((n - 1)))" && return 1
    [ "$n" -lt "$TOPE" ] && return 0
    con "$ult" 'altos?' || con "$ult" 'etiquetadas?'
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

# Los `#` y `##` que un PRD repite con el mismo texto, fuera de un bloque entre tres acentos graves,
# uno por línea y al repetirse. Los `###` se repiten con razón: «Criterios» en cada apartado.
secciones_repetidas() {
    awk '{ sub(/\r$/, "") }
         /^[ \t]*```/ { dentro = !dentro; next }
         !dentro && /^##?[ \t]/ {
             t = $0; n = ($0 ~ /^##/) ? "##" : "#"
             sub(/^#+[ \t]+/, "", t); gsub(/[ \t]+/, " ", t); sub(/ $/, "", t)
             if (t != "" && visto[n " " t]++ == 1) print n " " t
         }' "$1" 2>/dev/null
}
# La última entrada de la bitácora, la única que el agente puede arreglar: en la siguiente. Sin
# fecha y hora, con una acción que no es del ciclo, o antes que la de encima.
aviso_bitacora() {
    local f=openspec/ciclo.md ult pen u p a re='^## ([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}) · (.+)$'
    [ -f "$f" ] || return 0
    ult="$(grep -E '^## ' "$f" | tail -1)"
    pen="$(grep -E '^## ' "$f" | tail -2 | sed -n '1{$!p;}')"
    [ -n "$ult" ] || return 0
    if ! [[ $ult =~ $re ]]; then
        echo "⚠ la última entrada de $f no lleva fecha y hora como «## AAAA-MM-DD HH:MM · <acción>»: «${ult}»"
    else
        u="${BASH_REMATCH[1]//[^0-9]/}"; a="${BASH_REMATCH[2]%% · *}"
        es_accion "$a" || echo "⚠ la acción de la última entrada de $f no es del ciclo: «${a}»"
        # La de encima puede llevar solo la fecha: se compara lo que lleve.
        p="$(printf '%s\n' "$pen" | sed -nE 's/^## ([0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2})?).*/\1/p')"
        p="${p//[^0-9]/}"
        if [ -n "$p" ] && [ "${u:0:${#p}}" -lt "$p" ]; then
            echo "⚠ la última entrada de $f va antes que la de encima: «${ult}»"
        fi
    fi
    return 0
}

LISTA_PRDS=""
[ -d "$PRDS" ] && LISTA_PRDS="$(find "$PRDS" -mindepth 1 -maxdepth 1 -type f -name '*.md' 2>/dev/null \
                                | sed 's|^\./||' | sort -V)"

# Un cambio en curso se busca entre TODOS los activos que citan un PRD, esté o no en `PRDS`: si
# su PRD se renombró, el cambio sigue a medias y tiene que terminarse antes que ningún otro. Los
# que esperan al owner, igual, y con lo que esperan.
EN_CURSO=""; DESCONOCIDOS=""; EN_ESPERA=""; ESPERA_OWNER=""
while IFS="$T" read -r p c e; do
    [ "$e" = activo ] || continue
    printf '%s\n' "$LISTA_PRDS" | grep -qxF -- "$p" \
        || DESCONOCIDOS="${DESCONOCIDOS}   ${c} — cita «${p}», que no está en «${PRDS}»"$'\n'
    aprobado "$c" || continue
    [ -z "$(aparcado "$c")" ] || continue
    if espera_owner "$c"; then
        EN_ESPERA="${EN_ESPERA} ${c}"; ESPERA_OWNER="${ESPERA_OWNER}   ${c}"$'\n'
        while IFS='|' read -r estado num disp que; do
            [ "$estado" = contestada ] && continue
            ESPERA_OWNER="${ESPERA_OWNER}      ${num:-sin número}${disp:+, en $disp}: ${que} — ${estado//-/ }"$'\n'
        done < <(printf '%s' "$OWNER_TAREAS")
        continue
    fi
    [ -z "$EN_CURSO" ] || continue
    if empezado "$c" || { [ -n "$TAREAS_HECHAS" ] && [ "$TAREAS_HECHAS" -gt 0 ]; }; then EN_CURSO="$c"; fi
done < <(printf '%s' "$MAPA")

# Sin cambio en curso, lo que es código tiene que estar limpio: lo sucio es lo que deja un paso
# cortado entre archivar y commitear, y empezar otro encima lo mezclaría. Y lo que deja archivar,
# también: el que esperó al owner ya commiteó su código, y solo queda eso.
ARCHIVADO=(':(top)openspec/changes/archive' ':(top)openspec/specs')
SUCIO="$( { git -c core.quotePath=false --no-literal-pathspecs status --porcelain --untracked-files=all -- \
              "${CODIGO[@]}"
            git -c core.quotePath=false --no-literal-pathspecs status --porcelain --untracked-files=all -- \
              "${ARCHIVADO[@]}"; } 2>/dev/null)"

# Un recorrido por los PRDs en orden, que clasifica cada cambio activo suyo.
PRIMER_SIN_CAMBIO=""; PRIMER_APLICABLE=""
ESPERAN=""; APARCADOS=""; BLOQUEADOS=""; SIN_AUDITAR=""; SIN_VER=""; RONDAS=""
SIN_CERRAR=""; CIERRES=""
while IFS= read -r prd; do
    [ -n "$prd" ] || continue
    if [ -z "$(cambios_de "$prd")" ]; then
        [ -z "$PRIMER_SIN_CAMBIO" ] && PRIMER_SIN_CAMBIO="$prd"
        continue
    fi
    r="$(sin_cerrar "$prd")"
    if [ -n "$r" ]; then
        SIN_CERRAR="${SIN_CERRAR} ${prd}"
        CIERRES="${CIERRES}   ronda ${r} de ${prd}"$'\n'
    fi
    if pide_ronda "$prd"; then
        SIN_AUDITAR="${SIN_AUDITAR} ${prd}"
        r=$(( $(rondas "$prd") + 1 ))
        RONDAS="${RONDAS}   ronda ${r} de ${prd}"
        [ "$r" -ge "$TOPE" ] && RONDAS="${RONDAS} · con tope"
        RONDAS="${RONDAS}"$'\n'
    fi
    # Resuelto o no: con el arreglo de un alto ya propuesto, el PRD deja de estar resuelto.
    altos_sin_ver "$prd" && SIN_VER="${SIN_VER} ${prd}"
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
        case "$EN_ESPERA " in *" $c "*) continue ;; esac
        if [ -n "$PEND" ]; then
            BLOQUEADOS="${BLOQUEADOS}   ${c} — espera a: $(printf '%s' "$PEND" | tr '\n' ' ')"$'\n'; continue
        fi
        # El árbol y la marca de la rodaja son de un cambio solo: el que espera aún puede volver.
        if [ -n "$EN_ESPERA" ]; then
            BLOQUEADOS="${BLOQUEADOS}   ${c} — no se empieza mientras otro espera al owner"$'\n'; continue
        fi
        [ -z "$PRIMER_APLICABLE" ] && PRIMER_APLICABLE="$c"
    done < <(cambios_de "$prd" activo)
done < <(printf '%s\n' "$LISTA_PRDS")

if [ -n "$EN_CURSO" ]; then
    echo "aplica $EN_CURSO"
    echo "   (en curso: ya empezado; se termina antes de empezar otro)"
    recuento_tareas "$EN_CURSO"
    if [ "${TAREAS_TOTAL:-0}" -gt 0 ] && [ "$TAREAS_HECHAS" -eq "$TAREAS_TOTAL" ]; then
        echo "   todas sus tareas hechas: queda cerrar y archivar"
    fi
elif [ -n "$SUCIO" ]; then
    echo "revisa-árbol"
    l="$(printf '%s/, ' "${NO_CODIGO[@]}")"
    echo "   hay cambios sin commitear —en el código, fuera de ${l%, }, o en un archivado— y ningún cambio en curso; no se empieza nada encima:"
    printf '%s\n' "$SUCIO" | sed 's/^/   /'
elif [ -n "$SIN_CERRAR" ]; then
    echo "cierra-auditoría${SIN_CERRAR}"
    printf '%s' "$CIERRES"
    echo "   (la auditoría se cortó con algún arreglo ya propuesto y sin su «- Auditado:»: no se repite; cómo se cierra, en /kit-ciclo)"
elif [ -n "$SIN_AUDITAR" ]; then
    echo "audita${SIN_AUDITAR}"
    printf '%s' "$RONDAS"
    echo "   (una auditoría del repositorio los cubre a todos; qué abre cada hallazgo lo dice /kit-audita)"
elif [ -n "$SIN_VER" ]; then
    echo "espera-auditoría${SIN_VER}"
    echo "   (su última ronda dio algún hallazgo alto; sigue cuando el owner escriba «- Auditoría vista por el owner: AAAA-MM-DD» en cada uno, debajo de esa ronda)"
elif [ -n "$PRIMER_SIN_CAMBIO" ]; then
    echo "propone $PRIMER_SIN_CAMBIO"
    REPETIDAS="$(secciones_repetidas "$PRIMER_SIN_CAMBIO")"
    if [ -n "$REPETIDAS" ]; then
        echo "⚠ el PRD repite secciones:"
        printf '%s\n' "$REPETIDAS" | sed 's/^/   /'
        echo "   (no se propone: enséñaselas al owner, que arregla el PRD)"
    fi
elif [ -n "$PRIMER_APLICABLE" ]; then
    echo "aplica $PRIMER_APLICABLE"
elif [ -n "$ESPERAN" ]; then
    echo "espera-aprobación"
elif [ -n "$EN_ESPERA" ]; then
    echo "espera-owner${EN_ESPERA}"
    echo "   (solo les quedan pruebas o tareas del owner; sigue cuando las conteste)"
else
    echo "terminado"
fi
[ -z "$LISTA_PRDS" ] && echo "   no hay PRDs en «${PRDS}» (PRDS en kit.conf)"
aviso_bitacora

[ -n "$ESPERAN" ]    && { echo "esperan aprobación del owner:"; printf '%s' "$ESPERAN"; }
[ -n "$ESPERA_OWNER" ] && { echo "esperan al owner:"; printf '%s' "$ESPERA_OWNER"; }
[ -n "$APARCADOS" ]  && { echo "aparcados:"; printf '%s' "$APARCADOS"; }
[ -n "$BLOQUEADOS" ] && { echo "bloqueados:"; printf '%s' "$BLOQUEADOS"; }
[ -n "$FUERA" ]      && { echo "cambios activos fuera del ciclo (sin línea «- PRD:»):"; printf '%s' "$FUERA"; }
[ -n "$DESCONOCIDOS" ] && { echo "cambios activos con un PRD que no está en la carpeta:"; printf '%s' "$DESCONOCIDOS"; }
exit 0
