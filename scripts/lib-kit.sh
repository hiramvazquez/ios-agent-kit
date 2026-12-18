#!/usr/bin/env bash
# Piezas compartidas por los scripts del kit que corren DENTRO del repositorio de un
# proyecto. `lib-banco.sh` es el arnés de los bancos de pruebas; esto es para producción.
#
# No se carga solo: cada script hace `. "$DIR/lib-kit.sh"`, con `$DIR` resuelto ANTES de
# cambiar de directorio.

# cambio_activo — deja tres variables puestas:
#     ACTIVO     ruta del cambio OpenSpec activo SI HAY EXACTAMENTE UNO; vacío con ninguno
#                y vacío con varios
#     ACTIVOS_N  cuántos hay
#     ACTIVOS    las rutas de TODOS, una por línea y en el mismo orden, o vacío
#
# Con varios no se designa ninguno: nada dice cuál es el de la sesión, y una pieza que actúe
# sobre el primero afirma cosas del acuerdo de otro. Quien necesite uno lo recibe de quien lo
# invoca, o dice que hay varios. El orden de la lista lo fija `LC_ALL=C sort`, para que sea el
# mismo en cada invocación.
#
# Se llama SIN subshell —`cambio_activo` y luego `$ACTIVO`, nunca `$(cambio_activo)`—: una
# sustitución de comandos se comería dos de las tres. `ACTIVOS` es una cadena y no un array
# porque expandir un array vacío bajo `set -u` aborta en bash 3.2.
cambio_activo() {
    ACTIVO=""
    ACTIVOS=""
    ACTIVOS_N=0
    local d
    while IFS= read -r d; do
        [ -n "$d" ] || continue
        ACTIVOS_N=$((ACTIVOS_N + 1))
        ACTIVOS="${ACTIVOS}${d}"$'\n'
    done < <(find openspec/changes -maxdepth 1 -mindepth 1 -type d ! -name archive 2>/dev/null \
             | LC_ALL=C sort)
    # `if` y no `[ … ] && …`: como última orden, un `&&` fallido haría devolver 1 a la función.
    # SC2034: se lee en los scripts que cargan esta lib, no aquí.
    # shellcheck disable=SC2034
    if [ "$ACTIVOS_N" -eq 1 ]; then ACTIVO="${ACTIVOS%$'\n'}"; fi
}

# recuento_tareas <cambio> — deja dos variables puestas:
#     TAREAS_HECHAS  cuántas tareas de su `tasks.md` están marcadas
#     TAREAS_TOTAL   cuántas hay
#
# Las dos VACÍAS si el cambio no tiene `tasks.md`, y no a cero: «0/0 hechas» se lee como «no
# queda nada por hacer». Se llama SIN subshell. `|| true` y NO `|| echo 0`: `grep -c` imprime
# "0" Y sale con 1 sin coincidencias, y con "0\n0" la resta aborta en bash 3.2.
recuento_tareas() {
    TAREAS_HECHAS=""
    TAREAS_TOTAL=""
    [ -f "$1/tasks.md" ] || return 0
    local tareas pendientes
    tareas="$(cat "$1/tasks.md")"
    pendientes="$(printf '%s\n' "$tareas" | grep -c '^- \[ \]' || true)"
    TAREAS_TOTAL="$(printf '%s\n' "$tareas" | grep -cE '^- \[[ x]\]' || true)"
    # SC2034: se lee en los scripts que cargan esta lib, no aquí.
    # shellcheck disable=SC2034
    TAREAS_HECHAS=$((TAREAS_TOTAL - pendientes))
}

# valor_kitconf <variable> <por defecto> — imprime el valor de esa variable según el `kit.conf` de
# la raíz, o el valor por defecto si no la define. Lo carga en un subshell y sin `set -u`, que
# abortaría con cualquier variable sin definir de un `kit.conf` ajeno. LÍMITE DECLARADO: cargarlo
# ejecuta código del repositorio. Lo usan quienes solo leen (`estado.sh`, `ciclo.sh`,
# `doc-paquetes.sh`) y `normas_del_proyecto`.
valor_kitconf() {
    (
        set +u
        eval "$1=\$2"
        # shellcheck source=/dev/null
        [ -f kit.conf ] && . ./kit.conf >/dev/null 2>&1
        eval "printf '%s' \"\${$1}\""
    )
}

# principio_cambio <cambio> — deja una variable puesta:
#     SUELO  el commit ANTERIOR al que introdujo el `proposal.md` del cambio, o vacío
#
# Vacío si el proposal todavía no está commiteado —el caso normal cuando se juzga—: el cambio
# entero vive en el árbol de trabajo y el principio es HEAD. También vacío sin cambio. Única
# definición: la usan la rodaja, lo entregado y la medida del juez. Se llama SIN subshell.
principio_cambio() {
    SUELO=""
    [ -n "${1:-}" ] || return 0
    local intro
    # `--follow`: sin él, un `git mv` del directorio del cambio cuenta como la ADICIÓN del
    # proposal, y todo lo commiteado antes de renombrar desaparece.
    intro="$(git log --follow --diff-filter=A --format=%H -- "$1/proposal.md" 2>/dev/null | tail -1)"
    # shellcheck disable=SC2034
    if [ -n "$intro" ]; then SUELO="$(git rev-parse --verify --quiet "${intro}^" || echo "$intro")"; fi
}

# Las líneas de ronda, de presupuesto y de tipo que se leen del acuerdo. Una sola expresión por
# tipo de línea, aquí: la escribe `rodaja.sh --revisada` (la del revisor), `rodaja.sh --juzgada` (la
# del juez), quien orquesta (el presupuesto) y quien propone (el tipo, en `proposal.md`), y las leen
# `rodaja.sh` y `estado.sh`. Una línea con otro formato no se cuenta, y nadie avisa: es el límite
# declarado de `coste-del-juicio`. La de `rodaja.sh --cierra` dice lo que se archiva sin revisar.
RE_RONDA_REVISOR='^- Ronda [0-9]+ del revisor: '
RE_RONDA_JUEZ='^- Ronda [0-9]+ del juez: '
RE_PRESUPUESTO='^- Presupuesto del revisor: [0-9]+ ronda'
RE_SIN_REVISAR='^- Sin revisar al cerrar: '
RE_TIPO='^- Tipo: '
# Lo que toca un cambio y pide Opus sea cual sea su tipo: `- Toca: seguridad`, `- Toca: dinero` o
# las dos, en su `proposal.md`. No mueve el presupuesto de rondas.
RE_TOCA='^- Toca: '
# Las del visual: qué ficheros implementan una pantalla, cada comparación con su diff y lo que quedó
# sin comparar al cerrar. Van donde las rondas, fuera de la huella, y ninguna es ronda del revisor.
RE_VISTA='^- Vista: '
RE_RONDA_VISUAL='^- Ronda [0-9]+ del visual: '
RE_SIN_COMPARAR='^- Sin comparar al cerrar: '
# Lo que pidió el owner a mitad y va a su propio cambio: va donde las rondas, fuera de la huella, y
# `--cierra` no cierra mientras alguna no lleve flecha a un cambio que existe.
RE_PARA_SIGUIENTE='^- Para el siguiente: '

# celda_del_tipo <tipo> <columna> — imprime, sin espacios a los lados, la celda de esa columna en
# la fila del tipo de la tabla «Cuántas rondas merece esto», en el `docs/FLUJO.md` del kit, o nada
# si no está. La columna 1 es el tipo, la 2 las rondas y la 3 el modelo. La norma vive allí: la fila
# es la de primera celda `**<tipo>**`, comparada como texto.
# LÍMITE DECLARADO: si la tabla cambia de forma, no da celda y quien la lea dirá que el tipo no está
# en la tabla, que es falso; `verifica-rodaja.sh` lee la real y se pone en rojo antes de publicar.
celda_del_tipo() {
    [ -n "$1" ] || return 0
    T="**$1**" N="$2" awk -F'|' '
        /^## / { dentro = ($0 == "## Cuántas rondas merece esto") }
        dentro && NF > 3 {
            c = $2; gsub(/^ +| +$/, "", c)
            if (c == ENVIRON["T"]) { v = $(ENVIRON["N"] + 1); gsub(/^ +| +$/, "", v); print v; exit }
        }' "$DIR/../docs/FLUJO.md" 2>/dev/null
}

# rondas_del_tipo <tipo> — las rondas del revisor que da la tabla a ese tipo: la cifra que abre su
# celda (`celda_del_tipo`), o nada.
rondas_del_tipo() {
    local c
    c="$(celda_del_tipo "$1" 2)"
    if [[ $c =~ ^[0-9]+ ]]; then printf '%s\n' "${BASH_REMATCH[0]}"; fi
}

# tipo_del_cambio <cambio> — el de la última línea `- Tipo:` de su `proposal.md`, o nada.
tipo_del_cambio() {
    grep -E "$RE_TIPO" "$1/proposal.md" 2>/dev/null | tail -1 | sed -E 's/^- Tipo: *//; s/[[:space:]]+$//'
}

# modelo_recomendado <cambio> — imprime el modelo para la sesión que lo aplica y por qué:
# `opus (seguridad)` si su `proposal.md` lleva `- Toca:` con seguridad o dinero, y si no, el de su
# tipo en la tabla, `sonnet (dominio)`. Sin `- Tipo:`, o con un tipo que no está en la tabla, nada.
# Solo recomienda: el modelo lo elige el owner al abrir la sesión.
# LÍMITE DECLARADO: un `- Toca:` olvidado recomienda el modelo del tipo; nada lo comprueba.
modelo_recomendado() {
    local tipo modelo toca motivo=""
    tipo="$(tipo_del_cambio "$1")"
    modelo="$(celda_del_tipo "$tipo" 3)"
    [ -n "$modelo" ] || return 0
    toca="$(grep -E "$RE_TOCA" "$1/proposal.md" 2>/dev/null | tr '[:upper:]' '[:lower:]' || true)"
    [[ $toca == *seguridad* ]] && motivo="seguridad"
    [[ $toca == *dinero* ]] && motivo="${motivo:+$motivo, }dinero"
    if [ -n "$motivo" ]; then printf 'opus (%s)\n' "$motivo"; else printf '%s (%s)\n' "$modelo" "$tipo"; fi
}

# anota <fichero> <línea> — añade la línea al acuerdo, en una línea propia aunque el fichero no
# acabe en salto de línea.
anota() {
    [ -s "$1" ] && [ -n "$(tail -c1 "$1")" ] && echo >> "$1"
    printf '%s\n' "$2" >> "$1"
}

# El PRD y la aprobación de un cambio, como los leen `ciclo.sh` y `aprueba.sh`.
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

# fichero_rondas <cambio> — imprime dónde van las líneas de ronda: `tasks.md`, o su
# `proposal.md` si el cambio no lleva lista. Es la regla que ya tenía el juez.
fichero_rondas() {
    if [ -f "$1/tasks.md" ]; then printf '%s\n' "$1/tasks.md"; else printf '%s\n' "$1/proposal.md"; fi
}

# huella_acuerdo <cambio> — 8 caracteres del sha256 del acuerdo SIN su lista de tareas:
# `design.md`, `proposal.md` y `specs/**/*.md`, en orden de ruta, cada uno con su ruta delante.
# Anotar tareas y rondas no mueve el alcance: fuera `tasks.md`, y fuera las líneas de ronda, de
# presupuesto, de cierre, del visual y de lo que va al siguiente, que sin lista de tareas van al
# final de `proposal.md`. Cada fichero pasa por `grep`, que además iguala el salto de línea final
# que añade quien anota. La lee la medida del juez: si difiere de la anotada en la ronda 1, el
# acuerdo cambió después de empezar a revisarse.
#
# LÍMITE DECLARADO: es una huella de bytes. Reformatear un párrafo la mueve igual que cambiar
# lo que dice.
huella_acuerdo() {
    (
        cd "$1" 2>/dev/null || exit 0
        { for f in design.md proposal.md; do [ -f "$f" ] && printf '%s\n' "$f"; done
          find specs -type f -name '*.md' 2>/dev/null; } | LC_ALL=C sort \
        | while IFS= read -r f; do
              printf '%s\n' "$f"
              grep -vE "$RE_RONDA_REVISOR|$RE_RONDA_JUEZ|$RE_PRESUPUESTO|$RE_SIN_REVISAR|$RE_VISTA|$RE_RONDA_VISUAL|$RE_SIN_COMPARAR|$RE_PARA_SIGUIENTE" "$f" || true
          done
    ) | shasum -a 256 | cut -c1-8
}

# rondas_cambio <cambio> — deja puestas, leídas de `fichero_rondas`:
#     REV_N        cuántas rondas del revisor hay anotadas
#     REV_ULTIMO   el veredicto de la última, o vacío
#     REV_HUELLA1  la huella del acuerdo anotada en la ronda 1, o vacío
#     PRESUPUESTO  las rondas declaradas, o vacío si no hay línea
#     JUEZ_N       cuántas rondas del juez hay anotadas
#     JUEZ_ULTIMO  el veredicto de la última, o vacío
#     TIPO              el de la línea `- Tipo:` de su `proposal.md`, o vacío
#     PRESUPUESTO_TIPO  las rondas que da a ese tipo la tabla (`rondas_del_tipo`), o vacío
#
# Se llama SIN subshell. `|| true` por lo mismo que en `recuento_tareas`.
rondas_cambio() {
    REV_N=0; REV_ULTIMO=""; REV_HUELLA1=""; PRESUPUESTO=""; JUEZ_N=0; JUEZ_ULTIMO=""
    local f rev juez
    # shellcheck disable=SC2034
    TIPO="$(tipo_del_cambio "$1")"
    # shellcheck disable=SC2034
    PRESUPUESTO_TIPO="$(rondas_del_tipo "$TIPO")"
    f="$(fichero_rondas "$1")"
    [ -f "$f" ] || return 0
    rev="$(grep -E "$RE_RONDA_REVISOR" "$f" 2>/dev/null || true)"
    juez="$(grep -E "$RE_RONDA_JUEZ" "$f" 2>/dev/null || true)"
    # shellcheck disable=SC2034
    if [ -n "$rev" ]; then
        REV_N="$(printf '%s\n' "$rev" | grep -c . || true)"
        REV_ULTIMO="$(printf '%s\n' "$rev" | tail -1 | sed -E 's/^- Ronda [0-9]+ del revisor: ([A-Z]+).*/\1/')"
        REV_HUELLA1="$(printf '%s\n' "$rev" | grep -E '^- Ronda 1 del revisor: ' | head -1 \
                       | sed -nE 's/.* · acuerdo ([0-9a-f]{8}).*/\1/p')"
    fi
    # shellcheck disable=SC2034
    if [ -n "$juez" ]; then
        JUEZ_N="$(printf '%s\n' "$juez" | grep -c . || true)"
        JUEZ_ULTIMO="$(printf '%s\n' "$juez" | tail -1 | sed -E 's/^- Ronda [0-9]+ del juez: ([A-Z-]+).*/\1/')"
    fi
    # shellcheck disable=SC2034
    PRESUPUESTO="$(grep -E "$RE_PRESUPUESTO" "$f" 2>/dev/null | tail -1 \
                   | sed -E 's/^- Presupuesto del revisor: ([0-9]+) ronda.*/\1/')"
}

# ficheros_entregados <cambio> — imprime, uno por línea, los ficheros que entrega el cambio
# FUERA de `openspec/`: lo que difiere desde su principio (`principio_cambio`, o `HEAD` si la
# propuesta no está commiteada) más los nuevos sin trackear. Fuera también `.claude/` y
# `.agent-kit/`, que son estado de herramientas. Pone `SUELO` como efecto lateral.
ficheros_entregados() {
    principio_cambio "$1"
    local fuera=(':(top)' ':(top,exclude)openspec' ':(top,exclude).claude' ':(top,exclude).agent-kit')
    { git -c core.quotePath=false --no-literal-pathspecs diff --name-only "${SUELO:-HEAD}" -- "${fuera[@]}" 2>/dev/null
      git -c core.quotePath=false --no-literal-pathspecs ls-files --others --exclude-standard -- "${fuera[@]}" 2>/dev/null
    } | LC_ALL=C sort -u
}

# juez_indicado <cambio> — mide el criterio con el que `/kit-acepta` dice cuándo merece la pena
# el juez. La norma vive allí; esto la mide. Deja puestas:
#     JUEZ_INDICADO  «si» o «no»
#     JUEZ_MOTIVO    por qué, con su medida
# y, de paso, las de `rondas_cambio`. Se llama SIN subshell.
#
# Dos criterios medibles: más de cinco ficheros entregados fuera de `openspec/`, o un acuerdo
# cuya huella ya no es la anotada en la ronda 1 del revisor. LÍMITE DECLARADO: el tercero
# —quien orquesta no es quien acordó— no se mide, y sin ronda 1 el segundo tampoco.
juez_indicado() {
    JUEZ_INDICADO="no"; JUEZ_MOTIVO=""
    local n motivos="" acuerdo
    n="$(ficheros_entregados "$1" | grep -c . || true)"
    [ "$n" -gt 5 ] && motivos="$n ficheros fuera de openspec/, más de cinco"
    rondas_cambio "$1"
    if [ -z "$REV_HUELLA1" ]; then
        acuerdo="sin ronda 1 del revisor, el acuerdo no se puede comparar"
    elif [ "$(huella_acuerdo "$1")" != "$REV_HUELLA1" ]; then
        motivos="${motivos:+$motivos · }el acuerdo cambió después de la ronda 1 del revisor"
    else
        acuerdo="acuerdo sin cambios desde la ronda 1"
    fi
    # shellcheck disable=SC2034
    if [ -n "$motivos" ]; then
        JUEZ_INDICADO="si"; JUEZ_MOTIVO="$motivos"
    else
        JUEZ_MOTIVO="$n fichero(s) fuera de openspec/ · $acuerdo"
    fi
}

# Lo que un cambio espera del owner es una tarea de su `tasks.md`, y el resultado, una línea debajo.
# Los formatos, y cuándo cuenta una como contestada, en `docs/FLUJO.md`, «Lo que espera del owner».
RE_TAREA_OWNER='^- \[([ x])\] ([0-9][0-9a-z.]* )?Owner(, en ([^:]+))?:( |$)(.*)$'
RE_RESULTADO_OWNER='^[[:space:]]*- Resultado: '

# tareas_del_owner <cambio> — deja puestas, leídas de su `tasks.md`:
#     OWNER_N           cuántas tareas del owner tiene
#     OWNER_PENDIENTES  cuántas no cuentan como contestadas, marcadas o no
#     OWNER_SIN_MARCAR  cuántas siguen `[ ]`
#     OWNER_TAREAS      una línea por tarea, `estado|número|dispositivo|qué`, con número y dispositivo
#                       vacíos si no los lleva. El estado es `contestada`, `sin-resultado`,
#                       `otro-dispositivo`, `falla-sin-cambio` o `resultado-sin-marcar`
#
# Se llama SIN subshell. Un resultado es de la tarea de encima, y si hay varios manda el último.
#
# LÍMITES DECLARADOS: una tarea del owner con otra forma cuenta como del agente, y un resultado con
# otra forma, como que no lo hay. No sabe si la prueba se hizo, ni si el código cambió después.
tareas_del_owner() {
    OWNER_N=0; OWNER_PENDIENTES=0; OWNER_SIN_MARCAR=0; OWNER_TAREAS=""
    [ -f "$1/tasks.md" ] || return 0
    local l marca="" num="" disp="" que="" res="" estado
    # La última línea, añadida, cierra la última tarea del fichero.
    while IFS= read -r l; do
        case "$l" in
            "- ["*) ;;
            *) if [[ $l =~ $RE_RESULTADO_OWNER ]]; then res="${l#*- Resultado: }"; fi; continue ;;
        esac
        if [ -n "$marca" ]; then
            estado="$(_estado_owner "$disp" "$res" "${1##*/}")"
            if [ "$marca" = " " ]; then
                OWNER_SIN_MARCAR=$((OWNER_SIN_MARCAR + 1))
                [ "$estado" = contestada ] && estado="resultado-sin-marcar"
            fi
            OWNER_N=$((OWNER_N + 1))
            [ "$estado" = contestada ] || OWNER_PENDIENTES=$((OWNER_PENDIENTES + 1))
            # shellcheck disable=SC2034
            OWNER_TAREAS="${OWNER_TAREAS}${estado}|${num}|${disp}|${que}"$'\n'
        fi
        marca=""; res=""
        if [[ $l =~ $RE_TAREA_OWNER ]]; then
            marca="${BASH_REMATCH[1]}"; num="${BASH_REMATCH[2]% }"
            disp="${BASH_REMATCH[4]}"; que="${BASH_REMATCH[6]}"
        fi
    done < <(cat "$1/tasks.md"; printf '\n- [\n')
}

# _estado_owner <dispositivo pedido, o vacío> <resultado, o vacío> <cambio> — imprime el estado, sin
# mirar la casilla. El resultado es `AAAA-MM-DD · <dispositivo> · <veredicto>`, y el veredicto empieza
# en el primer trozo con `bien`, `hecho` o `falla`. Si alguno de los suyos es una falla, es una falla.
_estado_owner() {
    local resto="$2" hecho=""
    [[ $resto =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}" · " ]] || { echo sin-resultado; return; }
    resto="${resto#* · }"
    while :; do
        case "$resto" in
            bien*|hecho*|falla*) break ;;
            *" · "*) hecho="$hecho ${resto%% · *}"; resto="${resto#* · }" ;;
            *) echo sin-resultado; return ;;
        esac
    done
    if [ -n "$1" ] && ! _mismo_dispositivo "$1" "$hecho"; then echo otro-dispositivo; return; fi
    case "$resto" in falla*|*" · falla"*) ;; *) echo contestada; return ;; esac
    # Una falla se arregla en otro cambio, ligado, que abre `/kit-telefono`.
    if cambio_ligado "$resto" "$3"; then echo contestada; else echo falla-sin-cambio; fi
}

# cambio_ligado <texto> <cambio propio> — vale si detrás de la última flecha del texto está el
# nombre de un cambio que existe, activo o archivado con su fecha delante, y no es el propio. Lo usan la
# falla de una prueba del owner y lo que va al siguiente. Se llama desde la raíz del repositorio.
cambio_ligado() {
    local c d
    [[ $1 == *→* ]] || return 1
    c="${1##*→}"; c="${c//\`/}"; c="${c# }"; c="${c% }"
    [[ $c =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ && $c != archive && $c != "$2" ]] || return 1
    for d in "openspec/changes/$c" openspec/changes/archive/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"$c"; do
        [ -d "$d" ] && return 0
    done
    return 1
}

# peticiones_sin_proponer <cambio> — imprime, una por línea, cada `- Para el siguiente:` de su
# `proposal.md` o su `tasks.md` que no lleva flecha a un cambio que existe (`cambio_ligado`). Los
# dos, y no solo donde van las rondas: una escrita en el otro se archivaría sin que nadie la viera.
#
# LÍMITE DECLARADO: una petición en otro fichero, o con otra forma, no la ve.
peticiones_sin_proponer() {
    local f l
    for f in "$1/proposal.md" "$1/tasks.md"; do
        [ -f "$f" ] || continue
        while IFS= read -r l || [ -n "$l" ]; do
            [[ $l =~ $RE_PARA_SIGUIENTE ]] || continue
            cambio_ligado "$l" "${1##*/}" || printf '%s\n' "$l"
        done < "$f"
    done
}

# _mismo_dispositivo <pedido> <hecho> — cada palabra del pedido tiene que estar en el hecho, sin
# mirar mayúsculas, y un simulador o un emulador, en español o en inglés, solo vale si el pedido lo
# nombra: sin eso, «simulador iPhone 17 Pro» pasaría por «iPhone».
_mismo_dispositivo() {
    local pedido hecho p
    pedido="$(_palabras "$1")"; hecho="$(_palabras "$2")"
    for p in simula emula; do
        case "$hecho" in *"$p"*) case "$pedido" in *"$p"*) ;; *) return 1 ;; esac ;; esac
    done
    for p in $pedido; do case "$hecho" in *" $p "*) ;; *) return 1 ;; esac; done
    return 0
}
# En minúsculas y separadas por un espacio. Por bytes, así que una tilde parte la palabra: en los dos
# lados igual.
_palabras() { printf ' %s ' "$1" | LC_ALL=C tr '[:upper:]' '[:lower:]' | LC_ALL=C tr -cs '[:alnum:]' ' '; }

# ── Las pantallas y sus maquetas ───────────────────────────────────────────────────────────────
# Los campos van separados por US, que no es blanco: `read` no junta dos campos vacíos seguidos.
US=$'\037'
# maquetas_de <fichero> — las líneas `- Maqueta: <pantalla> · <estado> · <ruta | no aplica: motivo>`,
# una por línea y con sus tres campos separados por US. Única lectura de esa línea: la usan `ciclo.sh`
# en el PRD y el visual en la propuesta.
maquetas_de() {
    tr -d '\r' 2>/dev/null < "$1" | awk -F ' · ' -v OFS="$US" '
        /^- Maqueta:/ {
            sub(/^- Maqueta:[ \t]*/, "")
            for (i = 1; i <= NF; i++) { sub(/^[ \t]+/, "", $i); sub(/[ \t]+$/, "", $i) }
            v = $3; for (i = 4; i <= NF; i++) v = v " · " $i
            print $1, ($2 == "vacio" ? "vacío" : $2), v
        }'
}

# maquetas_rutas <fichero> — como `maquetas_de`, con la ruta como la compara el ciclo (`limpia_ruta`): un
# enlace markdown o una ruta entre comillas valen igual. Las de «no aplica» y las vacías, tal cual.
maquetas_rutas() {
    local p e r
    maquetas_de "$1" | while IFS="$US" read -r p e r; do
        case "$r" in ""|[Nn]o\ aplica*) ;; *) r="$(printf '%s\n' "$r" | limpia_ruta)" ;; esac
        printf '%s%s%s%s%s\n' "$p" "$US" "$e" "$US" "$r"
    done
}

# maquetas_del_cambio <cambio> — deja en MAQUETAS_N cuántas `- Maqueta: <pantalla> · <estado> · <ruta>`
# cita su `proposal.md` con ruta: las de «no aplica», o sin ruta, no cuentan. Se llama SIN subshell.
# LÍMITE DECLARADO: no mira si la ruta existe; eso lo mira `ciclo.sh` en el PRD, al proponer.
maquetas_del_cambio() {
    # shellcheck disable=SC2034
    MAQUETAS_N="$(maquetas_de "$1/proposal.md" | awk -F"$US" '$3 != "" && $3 !~ /^[Nn]o aplica/ { n++ } END { print n + 0 }')"
}

# vistas_de <fichero> — las líneas `- Vista: <pantalla> · <fichero>[, <fichero>…]`, la última de cada
# pantalla: `<pantalla> US <fichero> US …`, sin acentos graves ni `./` delante.
vistas_de() {
    tr -d '\r' 2>/dev/null < "$1" | awk -v US="$US" '
        /^- Vista:/ {
            l = $0; sub(/^- Vista:[ \t]*/, "", l)
            i = index(l, " · "); if (!i) next
            p = substr(l, 1, i - 1); gsub(/^[ \t]+|[ \t]+$/, "", p)
            n = split(substr(l, i + 3), fs, ","); r = p
            for (j = 1; j <= n; j++) {
                f = fs[j]; gsub(/^[ \t`]+|[ \t`]+$/, "", f); sub(/^\.\//, "", f)
                if (f != "") r = r US f
            }
            if (!(p in v)) o[++k] = p
            v[p] = r
        }
        END { for (j = 1; j <= k; j++) print v[o[j]] }'
}

# pantallas_aprobadas — desde la raíz, las de los cambios archivados, una por pantalla y estado:
# `<pantalla> US <estado> US <maqueta> US <archivado> [US <fichero de su vista>…]`. Es la de una
# `- Maqueta:` con ruta en el `proposal.md` de un archivado; si la citan varios, la del último por el
# orden de sus directorios. Sin ficheros detrás, ese archivado no lleva su `- Vista:`.
pantallas_aprobadas() {
    local a
    find openspec/changes/archive -mindepth 1 -maxdepth 1 -type d 2>/dev/null | LC_ALL=C sort \
    | while IFS= read -r a; do
        { vistas_de "$(fichero_rondas "$a")" | sed "s/^/V$US/"
          maquetas_rutas "$a/proposal.md" | sed "s/^/M$US/"; } \
        | awk -F"$US" -v OFS="$US" -v US="$US" -v a="${a##*/}" '
            $1 == "V" { v[$2] = substr($0, length($2) + 4); next }
            $1 == "M" { m = $4; if (m == "" || m ~ /^[Nn]o aplica/) next
                        print $2, $3, m, a (v[$2] != "" ? US v[$2] : "") }'
      done | awk -F"$US" '{ k = $1 SUBSEP $2; if (!(k in r)) o[++n] = k; r[k] = $0 }
                          END { for (i = 1; i <= n; i++) print r[o[i]] }'
}

# pantallas_tocadas <cambio> — desde la raíz, las aprobadas que toca el cambio:
# `toca US <pantalla> US <estado> US <maqueta> US <archivado> US <fichero que la trae>`, y las que no
# llevan `- Vista:`: `sin-vista US <pantalla> US <estado> US <maqueta> US <archivado>`.
# La toca si entrega un fichero de su vista o uno de `COMPONENTES` que la vista usa: el que define un
# símbolo que la vista nombra, y los que definen un símbolo que esos nombran, hasta que no salgan más. Un símbolo es el nombre
# de una declaración sin sangría y fuera de `private` (`fun`, `class`, `object`, `interface`, `val`,
# `var`, `typealias`, tras sus anotaciones y modificadores); en una de extensión, el nombre tras el
# punto. Nombrarlo es tenerlo como palabra. Trae el primero que encuentra: la vista, o lo más cercano.
# LÍMITES DECLARADOS: es texto. Un símbolo en un comentario o en una cadena cuenta, un nombre repetido
# en dos ficheros cuenta en los dos, y un identificador con letras que no son ASCII se corta en la
# primera. Lo declarado dentro de una clase llega por ella. Antes del nombre se quitan los paréntesis
# emparejados, así que un `(` sin cerrar en una cadena de la misma línea lo esconde. De `COMPONENTES`
# solo se leen los `.kt`, y un fichero de la feature que no está en `- Vista:` no se sigue.
pantallas_tocadas() {
    local aprob d
    aprob="$(pantallas_aprobadas)"
    [ -n "$aprob" ] || return 0
    { ficheros_entregados "$1" | sed "s/^/E$US/"
      # shellcheck disable=SC2046  # varias rutas, y con comodines, como `FUENTES`
      for d in $(valor_kitconf COMPONENTES ''); do
          d="$(printf '%s\n' "${d%/}" | limpia_ruta)"
          [ -d "$d" ] && find "$d" -type f -name '*.kt'
      # Desde la raíz y sin `./`, como las rutas entregadas: con `COMPONENTES="."` no casaría ninguna.
      done | sed -e 's|^\./||' -e ':a' -e 's|/\./|/|' -e 'ta' -e 's|//*|/|g' | LC_ALL=C sort -u | sed "s/^/C$US/"
      printf '%s\n' "$aprob" | sed "s/^/A$US/"
    } | LC_ALL=C awk -F"$US" -v OFS="$US" -v US="$US" '
        function simbolos(f,    l, n, p, pt) {
            while ((getline l < f) > 0) {
                if (l == "" || l ~ /^[ \t]/) continue
                while (gsub(/\([^()]*\)/, "", l)) ;
                while (match(l, /^@[A-Za-z_][A-Za-z0-9_.:]*[ \t]*/)) l = substr(l, RLENGTH + 1)
                p = 0
                while (match(l, /^(public|internal|private|protected|inline|data|sealed|enum|abstract|open|final|expect|actual|suspend|operator|infix|tailrec|const|lateinit|value|annotation|inner|external|override)[ \t]+/)) {
                    if (substr(l, 1, 7) == "private") p = 1
                    l = substr(l, RLENGTH + 1)
                }
                if (p || !match(l, /^(fun|class|object|interface|val|var|typealias)[ \t]+/)) continue
                l = substr(l, RLENGTH + 1)
                if (match(l, /^interface[ \t]+/)) l = substr(l, RLENGTH + 1)
                while (gsub(/<[^<>]*>/, "", l)) ;
                sub(/^[ \t]+/, "", l)
                if (!match(l, /^[A-Za-z_][A-Za-z0-9_]*(\??\.[A-Za-z_][A-Za-z0-9_]*)*/)) continue
                n = split(substr(l, 1, RLENGTH), pt, ".")
                def[pt[n]] = def[pt[n]] US f
            }
            close(f)
        }
        function usos(f,    l, n, w, i, j, k, ds) {
            leido[f] = 1
            while ((getline l < f) > 0) {
                gsub(/[^A-Za-z0-9_]+/, " ", l); n = split(l, w, " ")
                for (i = 1; i <= n; i++) {
                    if (!(w[i] in def) || ((f, w[i]) in visto)) continue
                    visto[f, w[i]] = 1
                    k = split(substr(def[w[i]], 2), ds, US)
                    for (j = 1; j <= k; j++)
                        if (ds[j] != f && !((f, ds[j]) in arista)) { arista[f, ds[j]] = 1; usa[f] = usa[f] US ds[j] }
                }
            }
            close(f)
        }
        $1 == "E" { entregado[$2] = 1; next }
        $1 == "C" { comp[++nc] = $2; next }
        $1 == "A" { ap[++na] = $0; next }
        END {
            for (i = 1; i <= nc; i++) simbolos(comp[i])
            for (a = 1; a <= na; a++) {
                n = split(ap[a], c, US)
                if (n < 6) { print "sin-vista", c[2], c[3], c[4], c[5]; continue }
                trae = ""; nq = 0; cab = 1; split("", vis)
                for (j = 6; j <= n; j++) { q[++nq] = c[j]; vis[c[j]] = 1; if (trae == "" && (c[j] in entregado)) trae = c[j] }
                while (trae == "" && cab <= nq) {
                    f = q[cab++]; if (!(f in leido)) usos(f)
                    k = split(substr(usa[f], 2), ds, US)
                    for (m = 1; m <= k && trae == ""; m++) {
                        if (ds[m] in vis) continue
                        vis[ds[m]] = 1; q[++nq] = ds[m]
                        if (ds[m] in entregado) trae = ds[m]
                    }
                }
                if (trae != "") print "toca", c[2], c[3], c[4], c[5], trae
            }
        }'
}

# pares_del_cambio <cambio> — desde la raíz, lo que el cambio tiene que comparar, una línea por cosa:
#   par US <pantalla> US <estado> US <maqueta> US <de dónde>   vacío si es del cambio, o
#                                     `aprobada en <archivado>, la trae <fichero>`
#   no-aplica US <pantalla> US <estado> US <motivo>
#   falta-vista US <pantalla>          del cambio, con maqueta y sin `- Vista:`
#   vista-rota US <pantalla> US <fichero>   de su `- Vista:`, y no existe
#   sin-vista US <pantalla> US <archivado>  aprobada sin `- Vista:`: no se sabe si la toca
# Primero las del cambio, en su orden; una suya tapa la aprobada con la misma pantalla.
pares_del_cambio() {
    local propias tocadas vistas p f
    propias="$(maquetas_rutas "$1/proposal.md")"
    vistas="$(vistas_de "$(fichero_rondas "$1")")"
    tocadas="$(pantallas_tocadas "$1")"
    printf '%s\n' "$propias" | awk -F"$US" -v OFS="$US" '
        $3 ~ /^[Nn]o aplica/ { m = $3; sub(/^[Nn]o aplica:?[ \t]*/, "", m); print "no-aplica", $1, $2, m; next }
        $3 != "" { print "par", $1, $2, $3, "" }'
    printf '%s\n' "$propias" | awk -F"$US" '$3 != "" && $3 !~ /^[Nn]o aplica/ && !v[$1]++ { print $1 }' \
    | while IFS= read -r p; do
        f="$(printf '%s\n' "$vistas" | awk -F"$US" -v p="$p" '$1 == p')"
        if [ -z "$f" ]; then printf 'falta-vista%s%s\n' "$US" "$p"; continue; fi
        printf '%s\n' "$f" | tr "$US" '\n' | sed 1d | while IFS= read -r f; do
            [ -e "$f" ] || printf 'vista-rota%s%s%s%s\n' "$US" "$p" "$US" "$f"
        done
      done
    [ -n "$tocadas" ] || return 0
    { printf '%s\n' "$propias" | sed "s/^/P$US/"; printf '%s\n' "$tocadas"; } | awk -F"$US" -v OFS="$US" '
        $1 == "P" { propia[$2] = 1; propia[$2, $3] = 1; next }
        $1 == "toca" && !(($2, $3) in propia) {
            n = split($6, r, "/"); print "par", $2, $3, $4, "aprobada en " $5 ", la trae " r[n] }
        $1 == "sin-vista" && !($2 in propia) && !v[$2]++ { print "sin-vista", $2, $5 }'
}

# ronda_visual <cambio> — deja puestas, de la última `- Ronda N del visual: <VEREDICTO> · diff <huella>`
# de `fichero_rondas`: VIS_N (cuántas hay), VIS_ULTIMO y VIS_DIFF, vacíos sin ninguna. Sin subshell.
ronda_visual() {
    local r
    r="$(grep -E "$RE_RONDA_VISUAL" "$(fichero_rondas "$1")" 2>/dev/null || true)"
    # shellcheck disable=SC2034
    VIS_N="$(printf '%s' "$r" | grep -c . || true)"
    # shellcheck disable=SC2034
    VIS_ULTIMO="$(printf '%s\n' "$r" | tail -1 | sed -nE 's/^- Ronda [0-9]+ del visual: ([A-Z-]+).*/\1/p')"
    # shellcheck disable=SC2034
    VIS_DIFF="$(printf '%s\n' "$r" | tail -1 | sed -nE 's/.* · diff ([0-9a-f]{8}).*/\1/p')"
}

# firma_vigente — desde la raíz, deja puestas FIRMA8, los 8 primeros de la huella de la firma, y
# FIRMA_EMPEZADO, su `empezado:`; las dos vacías si `verifica.sh --comprueba` no la da por válida, que es
# la única definición de válida. Se mira una vez por proceso. Sin subshell.
firma_vigente() {
    [ -n "${_FIRMA_MIRADA:-}" ] && return 0
    _FIRMA_MIRADA=si; FIRMA8=""; FIRMA_EMPEZADO=""
    bash "$DIR/verifica.sh" --comprueba >/dev/null 2>&1 || return 0
    FIRMA8="$(sed '/^$/q' .agent-kit/verificacion.txt 2>/dev/null | sed -n 's/^diff: //p' | cut -c1-8)"
    # shellcheck disable=SC2034
    FIRMA_EMPEZADO="$(sed '/^$/q' .agent-kit/verificacion.txt 2>/dev/null | sed -n 's/^empezado: //p')"
}

# sin_comparar_escrita <cambio> — la última `- Sin comparar al cerrar:` del acuerdo, o nada si no hay o
# si detrás hay una ronda del visual. La leen `estado.sh` y `rodaja.sh --cierra`, que no la repite.
sin_comparar_escrita() {
    awk -v a="$RE_SIN_COMPARAR" -v r="$RE_RONDA_VISUAL" '$0 ~ a { l = $0 } $0 ~ r { l = "" } END { print l }' \
        "$(fichero_rondas "$1")" 2>/dev/null
}

# sin_comparar <cambio> — desde la raíz, imprime `- Sin comparar al cerrar: <pantalla · estado>, …` con
# los pares del cambio, o nada si no los tiene o si su última ronda del visual no es BLOQUEA y es del
# diff de la firma vigente. Sale con 3, sin imprimir, si el proyecto no declara `CAPTURAS`. Es la
# única cuenta: la imprimen `capturas.sh --sin-comparar` y `estado.sh`, y la escribe `rodaja.sh --cierra`.
sin_comparar() {
    [ -n "$(valor_kitconf CAPTURAS '')" ] || return 3
    local pares
    pares="$(pares_del_cambio "$1" | awk -F"$US" '$1 == "par" { printf "%s%s · %s", (n++ ? ", " : ""), $2, $3 } END { if (n) print "" }')"
    [ -n "$pares" ] || return 0
    ronda_visual "$1"; firma_vigente
    [ -n "$FIRMA8" ] && [ "$VIS_DIFF" = "$FIRMA8" ] && [ -n "$VIS_ULTIMO" ] && [ "$VIS_ULTIMO" != BLOQUEA ] && return 0
    printf -- '- Sin comparar al cerrar: %s\n' "$pares"
}

# MARCA_PUERTA — la línea que identifica un `pre-commit` como del kit. La escribe `verifica.sh`
# al generarlo y la leen `verifica.sh` (¿es mío el que hay?) y `estado.sh` (¿está instalada?).
# shellcheck disable=SC2034
MARCA_PUERTA="ios-agent-kit: puerta de commit"

# huella_diff — el sha256 de una FOTO DEL ÁRBOL DE TRABAJO, salvo `openspec/` y `.agent-kit/`.
# El árbol es lo que se compila y lo que se prueba, así que es lo que se firma.
#
# La foto la hace GIT, no este script: un índice aparte, `git add -A` y `write-tree`. El id de
# ese árbol ES la huella. Así entra lo que git sabe y nosotros no: submódulos (su commit),
# enlaces simbólicos (su destino, roto o no), permisos, borrados, y cualquier nombre de
# fichero —comillas, tabuladores, acentos, emoji— sin parsear una sola ruta.
#
# El índice y los objetos viven en `~/.cache/ios-agent-kit/foto/<hash de la raíz>` y SOBREVIVEN
# entre llamadas: son un caché. Sin él, cada foto rehashea el árbol entero y el hook de cada
# turno se va a segundos en un proyecto de verdad; con él, `add -A` solo toca lo que haya
# cambiado. Fuera del repositorio por dos razones: dentro, `add -A` se encontraría el propio
# caché y se añadiría a sí mismo mientras git escribe ahí —medido: la foto fallaba—, y
# preguntar por la firma no puede crear `.agent-kit/` en un repositorio que no pidió el kit.
# Es caché y nada más: borrarlo es siempre seguro y la siguiente foto lo reconstruye.
#
# Se hace `cd` a la raíz del repositorio: los pathspecs son relativos al directorio actual, y
# sin esto la huella cambiaría según desde dónde se llame —y las exclusiones no se aplicarían—.
#
# Esa es la lección de las dos rondas del revisor del 2026-09-20: la primera versión leía
# `git diff --name-only` y decidía con `[ -e ]`; con `core.quotePath` en true —su valor por
# defecto— una ruta con `ñ` salía citada, no se encontraba, y su contenido NO se hasheaba
# nunca, así que reescribirla entera tras firmar no movía la huella. Apagar el entrecomillado
# tapaba ese caso y dejaba los otros tres: comillas y tabuladores en el nombre, enlaces rotos
# y submódulos.
#
# **No depende del índice, a propósito.** Parte del índice solo para heredar su caché de
# stat —si no, cada foto rehashearía el árbol entero—, pero el `add -A` lo pone al día contra
# el árbol, así que lo que esté o no stageado no cambia el resultado. Stagear lo que ya se
# verificó, incluidos los ficheros nuevos que escribe `/kit-init`, no invalida la firma. Del
# índice se ocupa `indice_divergente`, abajo: son dos preguntas distintas.
#
# **No escribe en tu repositorio.** Los objetos que `add`/`write-tree` necesitan crear van al
# caché (`GIT_OBJECT_DIRECTORY`), con el del repositorio como alternativa de solo lectura.
# Medido: el número de objetos sueltos del repo no cambia.
#
# **Falla cerrada:** si algo impide fotografiar el árbol —un fichero sin permiso de lectura,
# un filtro de `.gitattributes` que no está instalado— devuelve 1 e imprime un `SIN-HUELLA…`
# IRREPETIBLE. Irrepetible a propósito: con una constante, un fallo que persiste se firma y
# después cuadra consigo mismo, y la puerta deja pasar cualquier árbol.
#
# Sin `openspec/`, porque es el acuerdo y no lo que se compila, y OpenSpec escribe ahí justo
# después de verificar: marcar tareas o archivar invalidaba una firma cuyo código no cambió.
# Sin `.agent-kit/` SIEMPRE, lo ignore el proyecto o no: es donde vive la propia firma, y
# dentro de la foto escribirla invalidaría la firma recién escrita.
#
# Única definición: la usan quien firma (`verifica.sh`), el hook `pre-commit` que genera (la
# copia con `declare -f`) y el digest de cada turno.
#
# LÍMITES DECLARADOS: lo que git ignora (`.gitignore`) no está en la foto, que es lo que se
# quiere —`build/`, `DerivedData/`—; lo que vive en `openspec/` tampoco, así que si un
# `kit.conf` verifica algo de ahí, un cambio posterior en ese directorio no lo invalida.
# caché_foto — imprime el directorio donde vive el caché de la foto de ESTE repositorio.
# Una sola definición: la usan la foto y quien la limpia.
cache_foto() {
    local raiz
    raiz="$(git rev-parse --show-toplevel 2>/dev/null)" || return 1
    printf '%s/ios-agent-kit/foto/%s\n' "${XDG_CACHE_HOME:-$HOME/.cache}" \
        "$(printf '%s' "$raiz" | shasum -a 256 | cut -c1-16)"
}

# limpia_copias_viejas — tira las copias del índice que dejó una foto que no llegó a terminar
# (un Ctrl-C, una sesión que se cae). Solo las de más de una hora: a esa edad ninguna está en
# uso, y una foto en marcha no puede quedarse sin la suya. Se llama al VERIFICAR, una vez por
# firma, y no en cada foto: ahí costaría un proceso por turno para limpiar lo que casi nunca
# hay. Lo cazó el revisor: sin esto se acumulan para siempre.
limpia_copias_viejas() {
    local c
    c="$(cache_foto)" || return 0
    find "$c" -name 'indice.??????' -mmin +60 -delete 2>/dev/null
    return 0
}

arbol_foto() {
    local raiz cache idx obj mio arbol alternativos rutas
    # Las dos rutas en UNA llamada: arrancar git cuesta ~60 ms en un portátil, y esto corre en
    # el hook de cada turno. `--git-path objects` y no `$raiz/.git/objects`: con un worktree
    # enlazado o un submódulo, el directorio de objetos no está donde parece.
    rutas="$(git rev-parse --show-toplevel --git-path objects 2>/dev/null)" || return 1
    raiz="$(printf '%s\n' "$rutas" | head -1)"
    alternativos="$(printf '%s\n' "$rutas" | tail -1)"
    # `--git-path` sale relativo al directorio ACTUAL, y abajo se hace `cd` a la raíz: se
    # absolutiza aquí, antes de moverse.
    case "$alternativos" in /*) ;; *) alternativos="$PWD/$alternativos" ;; esac
    # El caché vive FUERA del repositorio, junto al de dependencias. Dentro no puede: `add -A`
    # se lo encontraría y se añadiría a sí mismo mientras git escribe ahí, y la foto fallaba.
    # Además, preguntar por la firma no debe crear `.agent-kit/` en un repo que no pidió el kit.
    cache="$(cache_foto)" || return 1
    idx="$cache/indice"
    obj="$cache/objetos"
    mkdir -p "$obj" 2>/dev/null || return 1
    # Cada foto trabaja sobre su PROPIA copia del índice y la devuelve al terminar. El índice
    # compartido se lo disputarían dos fotos simultáneas —una sesión y un `git commit` en otra
    # terminal, o el digest y la puerta a la vez—: `git add` pierde el `index.lock` y el
    # perdedor rechazaba un commit legítimo. Medido por el revisor: 8 de 20 con dos fotos a la
    # vez. Copiar cuesta un milisegundo y el `mv` final es atómico, así que el caché queda
    # entero gane quien gane.
    # `mktemp` y no `$idx.$$`: dos fotos lanzadas desde el mismo shell comparten `$$` —y
    # también el estado de `$RANDOM`—, así que se pisarían el fichero entre ellas.
    mio="$(mktemp "$idx.XXXXXX" 2>/dev/null)" || return 1
    # Si todavía no hay caché, el temporal se BORRA: `mktemp` lo deja vacío y git rechaza un
    # índice de cero bytes. Sin fichero, git lo crea él.
    cp "$idx" "$mio" 2>/dev/null || rm -f "$mio"
    arbol="$(
        cd "$raiz" || exit 1
        export GIT_INDEX_FILE="$mio" GIT_OBJECT_DIRECTORY="$obj"
        export GIT_ALTERNATE_OBJECT_DIRECTORIES="$alternativos"
        # `openspec/` se excluye al AÑADIR, así no entra nunca en el índice del caché y no hay
        # que rehashearlo en cada foto. `.agent-kit/` no se puede excluir ahí: nombrar en el
        # pathspec de `add` una ruta que el proyecto ignora hace que salga con 1 aunque el
        # árbol esté bien, y aquí el código de salida tiene que poder creerse. Se quita del
        # índice después, y donde el proyecto ya lo ignora eso no cuesta nada.
        git --no-literal-pathspecs add -A -- ':(top)' ':(top,exclude)openspec/' >/dev/null 2>&1 \
            && git --no-literal-pathspecs rm -r --cached -q --ignore-unmatch -- ':(top).agent-kit/' >/dev/null 2>&1 \
            && git write-tree 2>/dev/null
    )"
    # Un valor IRREPETIBLE, no una constante: si fuera fija y la causa del fallo siguiera ahí
    # —un fichero sin permiso de lectura, un filtro de .gitattributes que no está instalado—,
    # la firma guardaría esa cadena, quien comprueba recalcularía la misma, cuadrarían, y la
    # puerta dejaría pasar cualquier árbol. Lo cazó el revisor el 2026-09-20 con reproducción.
    # Quien firma además mira el código de salida y se niega a firmar.
    if [ -n "$arbol" ]; then
        mv -f "$mio" "$idx" 2>/dev/null || rm -f "$mio"
    else
        # El caché se TIRA cuando la foto falla: si el índice quedó corrupto, copiarlo otra vez
        # repetiría el fallo para siempre —tres fotos seguidas en rojo, medido por el revisor—,
        # y es un caché: reconstruirlo cuesta una foto. Con esto, el estado corrupto se cura
        # solo, como ya hacía el índice ilegible.
        rm -f "$mio" "$idx"
        return 1
    fi
    printf '%s' "$arbol"
}

# huella_diff — el sha256 de la foto. Si no hay foto, devuelve 1 e imprime el valor de fallo.
huella_diff() {
    local arbol
    arbol="$(arbol_foto)" || { fallo_sin_huella; return 1; }
    printf '%s' "$arbol" | shasum -a 256 | cut -d' ' -f1
}

# cambios_entre_fotos <árbol> <árbol> — las rutas que difieren entre dos fotos. Los objetos
# de una foto viven en el caché, no en el repositorio, así que hay que decirle a git dónde.
cambios_entre_fotos() {
    local cache alternativos
    cache="$(cache_foto)" || return 1
    alternativos="$(git rev-parse --git-path objects 2>/dev/null)" || return 1
    case "$alternativos" in /*) ;; *) alternativos="$PWD/$alternativos" ;; esac
    GIT_OBJECT_DIRECTORY="$cache/objetos" GIT_ALTERNATE_OBJECT_DIRECTORIES="$alternativos" \
        git -c core.quotePath=false diff --name-only "$1" "$2" 2>/dev/null
}

# firma_dice <fichero> <línea> — ¿está esa línea, exacta, en la CABECERA de la firma?
#
# La cabecera acaba en la primera línea en blanco. Debajo va el informe, que copia la salida
# de los pasos que fallan: buscando en el fichero entero, un test que imprime «resultado:
# verde» y falla pasaba por verificado. Única definición, para todo el que juzga una firma.
firma_dice() {
    sed '/^$/q' "$1" 2>/dev/null | grep -qxF -- "$2"
}

# fallo_sin_huella — el valor que imprime la foto cuando no puede. Cambia ENTRE PROCESOS, que
# es donde importa: quien firma es un proceso y quien comprueba es otro, así que una firma
# escrita con este valor no puede cuadrar con la comprobación siguiente. Dentro del mismo
# proceso y llamado desde `$( )` sí se repite —la subshell hereda `$$`, `$RANDOM` y no devuelve
# el contador—, y eso está medido y aceptado: ningún llamador lo pide dos veces, y lo que cierra
# el agujero de verdad es que `verifica.sh` se niegue a firmar.
fallo_sin_huella() {
    : "${KIT_FOTOS_FALLIDAS:=0}"
    KIT_FOTOS_FALLIDAS=$((KIT_FOTOS_FALLIDAS + 1))
    echo "SIN-HUELLA-$$-${RANDOM}-${KIT_FOTOS_FALLIDAS}-$(date +%s)"
}

# indice_divergente — las rutas stageadas cuyo contenido NO es el del árbol. Vacío es que el
# índice no lleva nada que la huella no cubra.
#
# Es la otra mitad de la firma, y la que cierra el agujero que la huella del árbol sola deja
# abierto: stagear contenido y después devolver el fichero a su contenido de `HEAD` deja el
# árbol igual que al firmar, mientras `git commit` a secas se lleva el índice.
#
# La intersección de «rutas stageadas» (índice contra `HEAD`) con «rutas cuyo índice y árbol
# difieren» (`git diff` a secas). Si una ruta está en las dos, lo stageado no es lo verificado.
# Por rutas y no por contenido porque `git diff --name-only` ya compara contenido, y porque
# una lista de rutas es lo que hay que enseñar al bloquear. Mismos pathspecs que la huella,
# `openspec/` excluido incluido: el acuerdo no es lo que se compila. Única definición: la usan
# `verifica.sh`, su `--comprueba` y el hook que genera.
indice_divergente() {
    comm -12 \
        <(git -c core.quotePath=false --no-literal-pathspecs diff --cached --name-only -- ':(top)' ':(top,exclude)openspec/' ':(top,exclude).agent-kit/' | sort) \
        <(git -c core.quotePath=false --no-literal-pathspecs diff --name-only -- ':(top)' ':(top,exclude)openspec/' ':(top,exclude).agent-kit/' | sort)
}

# toolchain — imprime en UNA línea con qué se ha verificado: el `swift` del PATH, el Xcode
# seleccionado, y un aviso si el swift del PATH no es el que expone `xcrun`. En un repositorio
# Gradle (`gradlew` o el wrapper en la raíz), además el JDK, el Gradle del wrapper y el Kotlin del
# catálogo de versiones: `toolchain_gradle`.
#
# «Verificado» solo puede significar «verificado con el toolchain de esta máquina»; esto
# dice cuál. La divergencia se AVISA, no se bloquea: hay proyectos que usan un toolchain de
# swift.org a propósito. Una línea y corta: la consume el digest de cada turno, que lee la
# línea del marker en vez de volver a llamar aquí (detectar cuesta 0,3 s).
#
# LÍMITE DECLARADO: describe el entorno, no lo valida. Si no hay nada que interrogar dice «no
# identificado» y sale con 0: el kit se usa en repositorios sin Xcode.
toolchain() {
    local swift_path="" swift_xcrun="" xcode="" linea="" avisos=""

    command -v swift >/dev/null 2>&1 && swift_path="$(version_swift swift)"
    command -v xcrun >/dev/null 2>&1 && swift_xcrun="$(version_swift xcrun swift)"
    command -v xcodebuild >/dev/null 2>&1 \
        && xcode="$(xcodebuild -version 2>/dev/null | sed -n '1s/^Xcode //p')"

    # El del PATH es el que ejecuta la mayoría de los pasos de un `kit.conf`; si no hay, el de
    # `xcrun` es el que habría corrido.
    [ -n "$swift_path" ] && linea="Swift $swift_path" \
        || { [ -n "$swift_xcrun" ] && linea="Swift $swift_xcrun (vía xcrun)"; }
    [ -n "$xcode" ] && linea="${linea:+$linea · }Xcode $xcode"

    if [ -n "$swift_path" ] && [ -n "$swift_xcrun" ] && [ "$swift_path" != "$swift_xcrun" ]; then
        avisos="OJO: el swift del PATH ($swift_path) NO es el de Xcode ($swift_xcrun)"
    fi

    # Los avisos, al final: así la línea de un repositorio sin Gradle es la de siempre.
    if [ -e gradlew ] || [ -f gradle/wrapper/gradle-wrapper.properties ]; then
        toolchain_gradle
        linea="${linea:+$linea · }$TC_GRADLE"
        [ -n "$TC_AVISO" ] && avisos="${avisos:+$avisos · }$TC_AVISO"
    fi
    [ -n "$avisos" ] && linea="${linea:+$linea · }$avisos"

    printf '%s\n' "${linea:-no identificado}"
}

# toolchain_gradle — deja dos variables puestas, desde la raíz del repositorio:
#     TC_GRADLE  «JDK 21.0.13 (JAVA_HOME) · Gradle 8.10.2 · Kotlin 2.1.0»; lo que no se lee, no sale
#     TC_AVISO   el aviso si el JDK de JAVA_HOME no es el del PATH, o vacío
#
# Todo sale de ficheros: no ejecuta `gradlew` ni `java`, que arrancan un daemon o una JVM. El JDK,
# en el orden de `gradlew`: el de `JAVA_HOME` si está definido, si no el `java` del PATH, siguiendo
# sus enlaces hasta el `release` de su JDK. El `/usr/bin/java` de macOS no es un JDK sino un
# lanzador: ejecuta el de `JAVA_HOME` si está definido y, si no, el que elige
# `/usr/libexec/java_home`. Se hace lo mismo que él, sin arrancar nada.
#
# LÍMITE DECLARADO: el JDK que nombra puede no ser el que compila, porque `org.gradle.java.home` y
# `jvmToolchain` eligen otro sin que se vea desde fuera de Gradle. Y solo lee la `distributionUrl`
# del wrapper y un `kotlin = "<versión>"` en `[versions]`: otro formato no se nombra.
toolchain_gradle() {
    local home="" jdk_home="" jdk_path="" java="" gradle="" kotlin=""
    TC_GRADLE="" TC_AVISO=""

    [ -n "${JAVA_HOME:-}" ] && jdk_home="$(version_jdk "$JAVA_HOME")"
    if command -v java >/dev/null 2>&1; then
        java="$(sigue_enlaces "$(command -v java)")"
        if [ "$java" = /usr/bin/java ] && [ -n "${JAVA_HOME:-}" ]; then
            home="$JAVA_HOME"
        elif [ "$java" = /usr/bin/java ]; then
            home="$(/usr/libexec/java_home 2>/dev/null)"
        else
            home="$(dirname "$(dirname "$java")")"
        fi
        [ -n "$home" ] && jdk_path="$(version_jdk "$home")"
    fi

    if [ -n "${JAVA_HOME:-}" ]; then
        TC_GRADLE="JDK ${jdk_home:-sin identificar} (JAVA_HOME)"
        [ -n "$jdk_home" ] && [ -n "$jdk_path" ] && [ "$jdk_home" != "$jdk_path" ] \
            && TC_AVISO="OJO: el JDK de JAVA_HOME ($jdk_home) no es el del PATH ($jdk_path)"
    elif [ -n "$jdk_path" ]; then
        TC_GRADLE="JDK $jdk_path (PATH)"
    else
        TC_GRADLE="JDK sin identificar"
    fi

    [ -f gradle/wrapper/gradle-wrapper.properties ] && gradle="$(sed -nE \
        's/^distributionUrl=.*gradle-(.+)-(bin|all)\.zip[[:space:]]*$/\1/p' \
        gradle/wrapper/gradle-wrapper.properties | head -1)"
    [ -f gradle/libs.versions.toml ] && kotlin="$(awk '
        /^[[:space:]]*\[/ { dentro = ($0 ~ /^[[:space:]]*\[versions\][[:space:]]*$/); next }
        dentro && /^[[:space:]]*kotlin[[:space:]]*=[[:space:]]*"[^"]+"/ {
            sub(/^[^"]*"/, ""); sub(/".*$/, ""); print; exit }' gradle/libs.versions.toml)"
    [ -n "$gradle" ] && TC_GRADLE="$TC_GRADLE · Gradle $gradle"
    [ -n "$kotlin" ] && TC_GRADLE="$TC_GRADLE · Kotlin $kotlin"
    return 0
}

# version_jdk <directorio del JDK> — el `JAVA_VERSION` de su fichero `release`, o vacío.
version_jdk() {
    [ -f "$1/release" ] || return 0
    sed -n 's/^JAVA_VERSION="\{0,1\}\([^"]*\)"\{0,1\}[[:space:]]*$/\1/p' "$1/release" | head -1
}

# sigue_enlaces <ruta> — la ruta del fichero al que lleva, enlace a enlace. Sin `readlink -f`,
# que el macOS de antes de 12.3 no trae; con tope, por si un enlace da la vuelta.
sigue_enlaces() {
    local f="$1" destino n=0
    while [ -L "$f" ] && [ "$n" -lt 40 ]; do
        destino="$(readlink "$f")"
        case "$destino" in /*) f="$destino" ;; *) f="$(dirname "$f")/$destino" ;; esac
        n=$((n + 1))
    done
    printf '%s\n' "$f"
}

# version_swift <orden…> — la versión de Swift que anuncia esa orden, o vacío.
#
# El patrón NO exige el prefijo «Apple»: un toolchain de swift.org anuncia `Swift version
# 6.0.3`, y saltarlo en silencio atribuiría la corrida al Swift de `xcrun`. `head -1` porque
# `swift --version` imprime también la línea del target.
version_swift() {
    "$@" --version 2>/dev/null | sed -n 's/.*Swift version \([0-9][0-9.]*\).*/\1/p' | head -1
}

# derivados_propios <raíz> — deja una variable puesta:
#     DD_PROPIO  array con los directorios de DerivedData que son de ESE repositorio
#
# Se llama SIN subshell: un array no sobrevive a una sustitución de comandos. Sin acotar, un
# `find` sobre DerivedData devuelve los paquetes de TODOS los proyectos de la máquina.
#
# LA HEURÍSTICA, DECLARADA. Xcode nombra cada carpeta `<Proyecto>-<hash>`, donde `<Proyecto>`
# es el nombre del `.xcodeproj` o `.xcworkspace`. Se aproxima con el nombre del directorio del
# repositorio, que coincide en el caso común. Lo que se pierde, y no todo es seguro:
#
#   (a) Falso negativo si el `.xcodeproj` se llama distinto de la carpeta: no encuentra su
#       propio DerivedData y se calla. Ese es el lado seguro.
#   (b) Dos repositorios con el mismo nombre de carpeta comparten el filtro.
#   (c) **Y este NO es seguro:** el hash no está restringido en el patrón, así que un proyecto
#       cuyo nombre EMPIECE por el tuyo más un guion casa igual. Un repositorio `spm` recibe lo
#       de `spm-pro-<hash>`. Acotarlo de verdad —exigir la forma del hash, o leer el
#       `info.plist` de cada carpeta— es otra decisión con su propia medición.
#
# `nullglob` deja el array VACÍO si nada casa. Quien lo use debe expandirlo con
# `${DD_PROPIO[@]+"${DD_PROPIO[@]}"}`: en bash 3.2 expandir un array vacío bajo `set -u` aborta.
derivados_propios() {
    local proyecto="${1##*/}" _ng
    # Se RESTAURA el estado previo en vez de apagarlo: un `shopt -u` incondicional destruye el
    # `nullglob` de quien llame, y `shopt -p` imprime justo el comando que lo deja como estaba.
    _ng="$(shopt -p nullglob)"
    shopt -s nullglob
    # SC2034: shellcheck no ve el uso porque está en los scripts que cargan esta lib, no aquí.
    # shellcheck disable=SC2034
    DD_PROPIO=("$HOME/Library/Developer/Xcode/DerivedData/${proyecto}-"*)
    eval "$_ng"
}

# Las reglas de `kit.conf`. Un proyecto las declara dentro de una función `reglas()`, como declara
# sus pasos dentro de `verificaciones()`, y las corren `verifica.sh` —como un paso más, «reglas del
# proyecto»— y `reglas.sh`, sin compilar nada. El motor es `reglas.py`; aquí solo se le pasan los
# argumentos. Cada regla rota suma uno a REGLAS_ROTAS. Los DIR por defecto son `FUENTES`.
#
#   regla "<nombre>" '<ficheros>' '<expresión>' [DIR…] [excepto '<ruta>'…]
#   regla_tests "<nombre>" '<ficheros>' '<expresión>' [DIR…] [excepto '<ruta>'…]   ← solo los tests
#   regla_secretos
#   regla_consola [DIR…]
#   regla_http [DIR…]
#   regla_catch_mudo '<función del registro>' [DIR…] [excepto '<patrón>'…]
#
# Se cargan siempre, y un `kit.conf` que no las usa no cambia en nada.
#
# Con `REGLAS_SOLO=<ruta>` (relativa a la raíz del repositorio) miran ese fichero y ningún otro: es
# lo que hace `reglas.sh --fichero` y el hook que corre al escribir. Una regla que no aplica a ese
# fichero no dice nada, y para no arrancar python por cada una se descarta antes aquí: el fichero
# tiene que estar bajo uno de sus DIR y, en `regla`, su nombre tiene que casar con el patrón. Lo
# demás —extensión, tests, generados, excepciones— lo decide `reglas.py --solo`.
FUENTES_POR_DEFECTO="App Sources Packages"
KIT_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REGLAS_ROTAS=0
# Vacía al cargar, y no heredada del entorno: una variable suelta haría que `verifica.sh` firmara
# habiendo mirado un solo fichero. La pone `reglas.sh`.
REGLAS_SOLO=""
_reglas_py() {
    local tipo="$1"; shift
    # `-I -S`: sin `PYTHON*` ni el `site` del venv del proyecto; el porqué, en `inyecta-contexto.sh`.
    python3 -I -S "$KIT_SCRIPTS/reglas.py" "$tipo" ${REGLAS_SOLO:+--solo "$REGLAS_SOLO"} "$@" \
        || REGLAS_ROTAS=$((REGLAS_ROTAS + 1))
}

# _no_aplica [<patrón de nombre>] — con `REGLAS_SOLO`, sale con 0 si ese fichero no está bajo ninguno
# de `_DIRS`, o si su nombre no casa con el patrón: la regla no aplica. Sin `REGLAS_SOLO`, sale con 1.
_no_aplica() {
    [ -n "$REGLAS_SOLO" ] || return 1
    local d
    if [ -n "${1:-}" ]; then
        # shellcheck disable=SC2254
        case "${REGLAS_SOLO##*/}" in $1) ;; *) return 0 ;; esac
    fi
    for d in "${_DIRS[@]}"; do
        d="${d%/}"; d="${d#./}"
        # Un DIR que no es una ruta relativa simple lo decide `reglas.py`, que compara absolutas.
        case "$d" in ""|.|/*|*..*|*/./*|*//*) return 1 ;; esac
        case "$REGLAS_SOLO" in "$d"/*) return 1 ;; esac
    done
    return 0
}

# _parte_excepto <args…> — deja en _DIRS los argumentos hasta `excepto`, y en _EXCEPTO los de
# después, cada uno precedido de `--excepto`. Sin DIR, los de `FUENTES`.
_parte_excepto() {
    _DIRS=(); _EXCEPTO=()
    while [ $# -gt 0 ] && [ "$1" != excepto ]; do _DIRS+=("$1"); shift; done
    [ "${1:-}" = excepto ] && shift
    while [ $# -gt 0 ]; do _EXCEPTO+=(--excepto "$1"); shift; done
    # shellcheck disable=SC2206
    [ ${#_DIRS[@]} -eq 0 ] && _DIRS=(${FUENTES:-$FUENTES_POR_DEFECTO})
    return 0
}

regla() {
    local nombre="$1" ficheros="$2" expr="$3"; shift 3
    _parte_excepto "$@"
    _no_aplica "$ficheros" && return 0
    # Con `=`: una expresión que empieza por `-` no se toma por una opción.
    _reglas_py expresion --nombre="$nombre" --ficheros="$ficheros" --expr="$expr" \
        ${_EXCEPTO[@]+"${_EXCEPTO[@]}"} -- "${_DIRS[@]}"
}
# Como `regla`, pero mira solo los tests: los que `reglas.py` reconoce por su carpeta o su nombre.
regla_tests() {
    local nombre="$1" ficheros="$2" expr="$3"; shift 3
    _parte_excepto "$@"
    _no_aplica "$ficheros" && return 0
    _reglas_py expresion --tests --nombre="$nombre" --ficheros="$ficheros" --expr="$expr" \
        ${_EXCEPTO[@]+"${_EXCEPTO[@]}"} -- "${_DIRS[@]}"
}
regla_secretos() { _reglas_py secretos --nombre "secretos"; }
regla_consola() {
    _parte_excepto "$@"; _no_aplica && return 0
    _reglas_py consola --nombre "consola" -- "${_DIRS[@]}"
}
regla_http() {
    _parte_excepto "$@"; _no_aplica && return 0
    _reglas_py http --nombre "http" -- "${_DIRS[@]}"
}
regla_catch_mudo() {
    local registro="$1"; shift
    _parte_excepto "$@"; _no_aplica && return 0
    _reglas_py catch-mudo --nombre "catch mudo" --registro "$registro" \
        ${_EXCEPTO[@]+"${_EXCEPTO[@]}"} -- "${_DIRS[@]}"
}

# reglas_sin_cargar <kit.conf> — sale con 0 si el texto de `kit.conf` declara `reglas()` y, ya
# cargado, la función no existe. Pasa con un error de sintaxis, que hace a `.` dejar de leer, o con
# un heredoc mal cerrado, que se traga como texto lo que viene detrás: `reglas()` suele ir al final,
# y sin esto la firma saldría en verde sin haberlas mirado. Se pregunta DESPUÉS de cargar, y no con
# un `bash -n` antes, porque `bash -n` no ejecuta un `shopt -s extglob` del propio `kit.conf` y
# rechazaría uno válido. La usan `verifica.sh` y `reglas.sh`.
#
# LÍMITE DECLARADO: reconoce la declaración al principio de una línea —`reglas()`, `reglas ( )`,
# `function reglas`—, no detrás de otra cosa en la misma línea (`X=1; reglas() {`). Y una línea de
# texto que empiece por `reglas()` dentro de un heredoc o una cadena cuenta como declaración: sin
# una `reglas()` de verdad, bloquea la firma en vez de darla.
#
# declara_reglas <kit.conf> — sale con 0 si su texto declara `reglas()`, sin cargarlo. La usa también
# `reglas.sh` sobre un fichero, para no ejecutar un `kit.conf` sin reglas.
declara_reglas() {
    grep -Eq '^[[:space:]]*(function[[:space:]]+reglas([[:space:]({]|$)|reglas[[:space:]]*\([[:space:]]*\))' "$1"
}
reglas_sin_cargar() { declara_reglas "$1" && ! declare -F reglas >/dev/null; }

# normas_del_proyecto — desde la raíz del proyecto, donde está su `kit.conf`, lista las normas de las
# secciones que declara su `NORMAS`, con el formato y los límites de `reglas.py normas`. Sale con 0 si
# las lista; con 3 si no puede —una sección que no existe, una norma sin número, un número repetido,
# o un `kit.conf` que escribe `NORMAS` y, cargado, la deja vacía—, nombrando por qué; y con 4 si no
# hay `kit.conf` o no declara `NORMAS`. La usan `reglas.sh --normas` y `rodaja.sh --revisada`.
normas_del_proyecto() {
    local n
    [ -f kit.conf ] || return 4
    n="$(valor_kitconf NORMAS "")"
    if [ -z "${n//[[:space:]]/}" ]; then
        # Escrita con algún valor: `NORMAS=""` es no declararla.
        grep -Eq "^[[:space:]]*((export[[:space:]]+)?NORMAS=([^\"'[:space:]]|[\"']([^\"']|\$))|read[[:space:]].*[[:space:]]NORMAS([[:space:]]|\$))" kit.conf \
            || return 4
        echo "  ❌ kit.conf escribe NORMAS y, cargado, la deja vacía: un error de sintaxis o un heredoc sin cerrar la dejan fuera."
        return 3
    fi
    # `-I -S`: sin `PYTHON*` ni el `site` del venv del proyecto; el porqué, en `inyecta-contexto.sh`.
    printf '%s\n' "$n" | python3 -I -S "$KIT_SCRIPTS/reglas.py" normas || return 3
}

# reglas_del_proyecto — corre `reglas()` y sale con 1 si alguna regla se rompió. Un comando de
# `reglas()` que falla —una errata como `regla_secreto`, que no existe— también cuenta como rota:
# si no, una regla mal escrita dejaría la firma en verde sin haber mirado nada. El `trap ERR` con
# `set -E` llega dentro de `reglas()`; las reglas que sí existen nunca lo disparan, porque
# `_reglas_py` cuenta su propio fallo. El retorno de `reglas` mismo no cuenta —el ERR salta entonces
# en `reglas_del_proyecto`—: ya contó el comando. Ojo: bash no dispara el ERR dentro de un `if` o
# de un `||`, así que esto no se llama así.
_regla_fallida() {
    [ "${FUNCNAME[1]:-}" = reglas_del_proyecto ] && return 0
    REGLAS_ROTAS=$((REGLAS_ROTAS + 1))
    echo "  ❌ en reglas() falla un comando: $BASH_COMMAND" >&2
}
reglas_del_proyecto() {
    REGLAS_ROTAS=0
    set -E; trap _regla_fallida ERR
    reglas
    trap - ERR; set +E
    [ "$REGLAS_ROTAS" -eq 0 ]
}

# reglas_sobre_tope [<docs>] — desde la raíz del proyecto, una línea por cada fichero de sus reglas
# escritas que pasa de su tope, con la medida y el tope; ninguna si no pasa ninguno. Mide:
#   - lo que Claude Code carga en cada sesión: `CLAUDE.md`, `.claude/CLAUDE.md`, `AGENTS.md` y lo que
#     importan con `@ruta`, hasta cuatro saltos y solo lo que git sigue. Tope, 200 líneas, lo que su
#     guía recomienda por fichero, o 25 KB, lo que la misma página aplica a `MEMORY.md`:
#     https://code.claude.com/docs/en/memory
#   - <docs>, las de `ARQUITECTURA` en `kit.conf`, separadas por espacios. Tope, 50 KB: lo que da un
#     `Read` sin paginar, 25 000 tokens, a los 2,3 bytes por token medidos en dos docs en español:
#     https://code.claude.com/docs/en/tools-reference
# Los topes son fijos: uno que el proyecto puede subir se sube. La usan `verifica.sh` y `estado.sh`.
#
# LÍMITES DECLARADOS: no mira `.claude/rules/`, `.claude/AGENTS.md`, `CLAUDE.local.md`, los de
# subdirectorios ni una `@ruta` con espacios. Un `AGENTS.md` que `CLAUDE.md` no importa se mide
# igual, aunque Claude Code no lo cargue. Un fichero nuevo no se mide hasta que se stagea. Uno que se
# importa y además está en `ARQUITECTURA` sale dos veces, una por tope. Y de uno que no es UTF-8, el
# awk de macOS puede dar un error y perder los imports.
reglas_sobre_tope() {
    local nivel siguiente vistos=$'\n' salto f base i
    # `AGENTS.md` va después: si `CLAUDE.md` lo importa, sus saltos se cuentan desde ahí.
    for nivel in $'CLAUDE.md\n.claude/CLAUDE.md' AGENTS.md; do
        salto=0
        while [ -n "$nivel" ] && [ "$salto" -le 4 ]; do
            siguiente=""
            while IFS= read -r f; do
                [ -f "$f" ] || continue
                # El fichero al que lleva un enlace —`CLAUDE.md -> AGENTS.md`—, y su ruta como la da git.
                f="$(git -c core.quotePath=false --literal-pathspecs ls-files -- "$(sigue_enlaces "$f")" 2>/dev/null | head -1)"
                [ -n "$f" ] || continue
                case "$vistos" in *$'\n'"$f"$'\n'*) continue ;; esac
                vistos="${vistos}${f}"$'\n'
                _pasa_de "$f" 200 25
                base=""; case "$f" in */*) base="${f%/*}/" ;; esac
                while IFS= read -r i; do
                    case "$i" in /*) ;; *) i="$base$i" ;; esac
                    siguiente="${siguiente}${i}"$'\n'
                done < <(_importa "$f")
            done < <(printf '%s\n' "$nivel")
            nivel="$siguiente"; salto=$((salto + 1))
        done
    done
    for f in ${1:-}; do
        if [ -f "$f" ]; then _pasa_de "$f" "" 50; else echo "$f: está en ARQUITECTURA (kit.conf) y no es un fichero"; fi
    done
}

# _pasa_de <fichero> <líneas o vacío> <KB> — la línea de ese fichero, si pasa. El tope son KB de 1024
# bytes; la medida se enseña en miles de bytes.
_pasa_de() {
    local lineas bytes d que=""
    read -r lineas bytes < <(wc -lc < "$1")
    [ -n "$2" ] && [ "$lineas" -gt "$2" ] && que="$lineas líneas sobre $2"
    if [ "$bytes" -gt $(($3 * 1024)) ]; then
        d=$(((bytes + 50) / 100))
        que="${que:+$que y }$((d / 10)),$((d % 10)) KB sobre $3"
    fi
    [ -z "$que" ] || echo "$1 pasa de su tope: $que"
}

# _importa <fichero> — las rutas que importa con `@`, como las lee Claude Code: al principio de la
# línea o tras un espacio, y fuera de los bloques de código entre vallas y de lo que va entre
# comillas invertidas. Uno sangrado sí cuenta, también para Claude Code.
_importa() {
    awk '
        { sub(/\r$/, ""); l = $0; sub(/^[ \t]+/, "", l) }
        # Una valla no lleva comillas invertidas detrás: eso es código dentro de la línea.
        match(l, /^(````*|~~~~*)/) && (valla != "" || l !~ /^`/ || !index(substr(l, RLENGTH + 1), "`")) {
            marca = substr(l, 1, RLENGTH)
            if (valla == "") valla = marca
            else if (index(marca, valla) == 1 && substr(l, RLENGTH + 1) ~ /^[ \t]*$/) valla = ""
            next
        }
        valla == "" {
            gsub(/`+[^`]*`+/, "x", l)
            n = split(l, p, /[ \t]+/)
            for (i = 1; i <= n; i++) if (p[i] ~ /^@./) print substr(p[i], 2)
        }
    ' "$1"
}

# lee_entrada_hook — deja en ENTRADA el JSON que Claude Code da a un hook por stdin, o vacío. La usan
# los cuatro scripts de hook, `inyecta-contexto.sh`, `reglas.sh --al-escribir`, `aprueba.sh --guarda`
# e `informes.sh`.
#
# CON TOPE DE TIEMPO: `[ -t 0 ]` solo reconoce el caso terminal, y con un stdin que nunca cierra,
# esperar EOF es colgar la sesión. `read -t 1 -d ''` devuelve en cuanto llega EOF y corta al segundo
# si no llega; sin el JSON, cada hook decide qué pierde.
#
# LÍMITE DECLARADO: el bash 3.2 de macOS lee una tubería byte a byte, y si el segundo se acaba antes
# del EOF, `read` descarta lo leído. Por encima de unos 2,5 MiB —medido en reposo; menos con la
# máquina cargada— ENTRADA queda vacía y el hook actúa como si no hubiera recibido nada.
# SC2034: ENTRADA la leen los scripts que llaman a esta función, no esta lib.
# shellcheck disable=SC2034
lee_entrada_hook() {
    ENTRADA=""
    [ -t 0 ] || IFS= read -r -t 1 -d '' ENTRADA 2>/dev/null || true
}
