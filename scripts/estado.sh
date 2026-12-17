#!/usr/bin/env bash
# /kit-estado: ¿cómo estamos? En una pantalla y al instante, sin compilar ni tocar nada.
#
# Los demás comandos del kit sirven para HACER —verificar, revisar, juzgar—, y el único que
# ya decía parte de esto, `/kit-verifica`, ejecuta el `kit.conf` entero: en un proyecto iOS
# son minutos, y una pregunta que tarda minutos no se hace.
#
# NO DECIDE NADA. Cada línea la decide otra pieza, y aquí solo se junta:
#   - lo que espera del owner, lo primero: sus tareas sin contestar, de `tareas_del_owner`
#     (`lib-kit.sh`), las líneas abiertas de `openspec/pendientes-del-owner.md` y los cambios con
#     maquetas sin ninguna prueba en un dispositivo, de `maquetas_del_cambio` (`lib-kit.sh`);
#   - el trabajo sin guardar, de `git status`;
#   - los cambios activos y sus tareas, de `cambio_activo` y `recuento_tareas` (`lib-kit.sh`);
#   - sus rondas, su tipo y si el juez está indicado, de `rondas_cambio` y `juez_indicado`
#     (`lib-kit.sh`), y lo que va al siguiente sin su cambio, de `peticiones_sin_proponer`;
#   - con `CAPTURAS` en `kit.conf`, si se comparó con la maqueta, de `sin_comparar` y
#     `pares_del_cambio` (`lib-kit.sh`);
#   - la firma, de `verifica.sh --comprueba`, que es el veredicto de la puerta de commit;
#   - el tamaño de las reglas escritas, de `reglas_sobre_tope` (`lib-kit.sh`);
#   - la lógica repetida, de `busca-duplicados.py`;
#   - la versión del kit, de su `plugin.json`.
# Si una de estas respuestas se calculara aquí por su cuenta, podría contradecir a la pieza
# que de verdad decide.
#
# SOLO LEE. No toca el árbol de trabajo, no crea `.agent-kit/` y no consulta ningún remoto.
# `GIT_OPTIONAL_LOCKS=0` impide que `git status` reescriba el índice de paso.
#
# Sale con 0 siempre que haya podido mirar, aunque lo que cuente esté en rojo: es una pregunta,
# no una puerta. Fuera de un repositorio git sale con 1, como sus hermanos.
#
# LÍMITES DECLARADOS:
#   - «Sin empujar» y «sin traer» son respecto al último `fetch`: mirar el remoto exige red.
#   - Carga `kit.conf` para saber dónde buscar duplicados y qué doc de arquitectura medir, y
#     cargarlo ejecuta código del repositorio.
#   - Del detector de duplicados se queda con sus líneas de resumen, que reconoce por el emoji
#     con el que empiezan. Si el detector cambia esos emojis, la línea desaparece sin avisar.
#   - Su banco, `verifica-estado.sh`, mira lo del owner y la línea del juez, y `verifica-capturas.sh`,
#     la del visual. El resto de la salida no la comprueba nada salvo leerla; lo que decide cada línea
#     sí vive en piezas con banco.
#   - Una tarea del owner con otra forma cuenta como del agente, y no sale en su bloque.
#   - El aviso de las maquetas dice que un cambio no tiene ninguna prueba en un dispositivo, no que
#     falte la de una pantalla o la de un teléfono.
#   - Una línea de ronda, de presupuesto o de tipo escrita a mano con otro formato no se cuenta, y
#     aquí no se avisa de ella.
#   - El `git diff HEAD` con el que `verifica.sh --comprueba` calcula la huella sí refresca la
#     caché del índice (`.git/index`): `GIT_OPTIONAL_LOCKS` lo respeta `git status`, y `git
#     diff` no. Lo stageado no cambia; evitarlo exigiría cambiar la huella.
set -uo pipefail
export GIT_OPTIONAL_LOCKS=0

# `$DIR` antes del `cd`, por lo mismo que en el resto de scripts del kit.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

# Se comprueba la RESOLUCIÓN, no el `cd`: `cd ""` devuelve 0 en bash (spec `raiz-de-trabajo`).
RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git"; exit 1; }
cd "$RAIZ" || exit 1

# ── Espera del owner ───────────────────────────────────────────────────────────────────────────
# Lo primero, porque nadie más puede hacerlo. Lo de un cambio está en su `tasks.md` y lo demás en el
# fichero: aquí se juntan al leer, para que no haya dos copias. Los formatos, en `docs/FLUJO.md`.
PENDIENTES="openspec/pendientes-del-owner.md"
RE_PENDIENTE='^- \[ \] [0-9]{4}-[0-9]{2}-[0-9]{2} · .+ · bloquea: .*[^[:space:]]'
RE_ABIERTA='^[[:space:]]*- \[ \]'
OWNER=""; MAL_ESCRITAS=0
cambio_activo
while IFS= read -r c; do
    tareas_del_owner "$c"
    CON_DISPOSITIVO=""
    while IFS='|' read -r estado num disp que; do
        [ -n "$disp" ] && CON_DISPOSITIVO=si
        [ "$estado" = contestada ] && continue
        OWNER="${OWNER}  · ${c##*/} · ${num:-sin número}${disp:+, en $disp}: ${que} — ${estado//-/ }"$'\n'
    done < <(printf '%s' "$OWNER_TAREAS")
    # Pantallas con maqueta y ninguna prueba en un dispositivo: se vieron solo en el simulador. El
    # comando va entero: con argumentos, Claude Code no reconoce el nombre corto.
    maquetas_del_cambio "$c"
    if [ "$MAQUETAS_N" -gt 0 ] && [ -z "$CON_DISPOSITIVO" ]; then
        OWNER="${OWNER}  ⚠️  ${c##*/}: cita $MAQUETAS_N maqueta(s) y no tiene ninguna prueba en el teléfono — la escribe /ios-agent-kit:kit-telefono ${c##*/}"$'\n'
    fi
done < <(printf '%s' "$ACTIVOS")
if [ -f "$PENDIENTES" ]; then
    while IFS= read -r l || [ -n "$l" ]; do
        if [[ $l =~ $RE_PENDIENTE ]]; then OWNER="${OWNER}  · ${l#"- [ ] "}"$'\n'
        elif [[ $l =~ $RE_ABIERTA ]]; then MAL_ESCRITAS=$((MAL_ESCRITAS + 1)); fi
    done < "$PENDIENTES"
fi
if [ -z "$OWNER" ] && [ "$MAL_ESCRITAS" -eq 0 ]; then
    echo "▶ Espera del owner: nada"
else
    echo "▶ Espera del owner"
    printf '%s' "$OWNER"
    [ "$MAL_ESCRITAS" -gt 0 ] && echo "  ⚠️  $MAL_ESCRITAS línea(s) abierta(s) de $PENDIENTES sin su formato, y no se enseñan: «- [ ] AAAA-MM-DD · qué · bloquea: qué, o nada»"
fi
echo

# ── Trabajo sin guardar ────────────────────────────────────────────────────────────────────────
# Una sola llamada: la cabecera `## ` trae rama, upstream y adelantados/atrasados, y cada línea
# `XY ruta` dice si el fichero está stageado (X) o tiene cambios sin stagear (Y). Las cadenas de
# la cabecera en `--porcelain` no se traducen.
#
# `--untracked-files=all` para contar FICHEROS sin trackear y no directorios.
CAB=""; STAGEADOS=0; SIN_STAGEAR=0; SIN_TRACKEAR=0
while IFS= read -r l; do
    case "$l" in
        "## "*) CAB="${l#"## "}" ;;
        "??"*)  SIN_TRACKEAR=$((SIN_TRACKEAR + 1)) ;;
        *)      [ "${l:0:1}" != " " ] && STAGEADOS=$((STAGEADOS + 1))
                [ "${l:1:1}" != " " ] && SIN_STAGEAR=$((SIN_STAGEAR + 1)) ;;
    esac
done < <(git status --porcelain=v1 --branch --untracked-files=all 2>/dev/null)

# «No commits yet on » se quita ANTES de partir la cabecera: un clon de un repositorio vacío
# trae upstream igual (`No commits yet on main...origin/main [gone]`).
SIN_COMMITS=""
case "$CAB" in "No commits yet on "*) CAB="${CAB#"No commits yet on "}"; SIN_COMMITS=", sin commits todavía" ;; esac
SIGUE=""
case "$CAB" in
    "HEAD (no branch)"*) RAMA="ninguna: HEAD suelto" ;;
    *"..."*)             RAMA="${CAB%%...*}"; SIGUE="${CAB#*...}"; SIGUE="${SIGUE%% \[*}" ;;
    *)                   RAMA="${CAB%% \[*}" ;;
esac
RAMA="${RAMA}${SIN_COMMITS}"
# Los nombres de rama no admiten espacios, así que «ahead » y «behind » solo pueden ser del
# corchete del final.
ADELANTE=0; ATRAS=0
case "$CAB" in *"ahead "*)  ADELANTE="${CAB#*ahead }"; ADELANTE="${ADELANTE%%[],]*}" ;; esac
case "$CAB" in *"behind "*) ATRAS="${CAB#*behind }";   ATRAS="${ATRAS%%]*}" ;; esac

echo "▶ ${RAIZ##*/} · rama ${RAMA}"
echo "  sin guardar: $STAGEADOS stageado(s) · $SIN_STAGEAR sin stagear · $SIN_TRACKEAR sin trackear"
if [ -z "$SIGUE" ]; then
    echo "  sin upstream: no sigue ninguna rama remota"
else
    case "$CAB" in
        *"[gone]") echo "  sigue a ${SIGUE}, que ya no existe en el remoto" ;;
        *)         echo "  $ADELANTE sin empujar · $ATRAS sin traer, respecto a $SIGUE en el último fetch" ;;
    esac
fi

# ── Cambios activos ────────────────────────────────────────────────────────────────────────────
# TODOS, no solo el primero: el digest de cada turno habla de uno, y aquí se pregunta por el total.
echo
if [ ! -d openspec ]; then
    echo "▶ OpenSpec: este repositorio no lo usa"
else
    if [ "$ACTIVOS_N" -eq 0 ]; then
        echo "▶ Cambios activos: ninguno"
    else
        echo "▶ Cambios activos: $ACTIVOS_N"
        CAPTURAS_DECL="$(valor_kitconf CAPTURAS '')"
        # `printf '%s'` y no `<<<`: `ACTIVOS` ya acaba en salto de línea, y un here-string le
        # añadiría otro, que se leería como un cambio vacío.
        while IFS= read -r c; do
            recuento_tareas "$c"
            if [ -n "$TAREAS_TOTAL" ]; then
                echo "  · ${c##*/} — tareas $TAREAS_HECHAS/$TAREAS_TOTAL hechas"
            else
                echo "  · ${c##*/} — sin lista de tareas"
            fi
            # Las rondas y el juez los deciden `rondas_cambio` y `juez_indicado`; aquí se pintan.
            juez_indicado "$c"
            if [ "$REV_N" -eq 0 ]; then
                REV="sin rondas${PRESUPUESTO:+ · presupuesto $PRESUPUESTO}"
            elif [ -z "$PRESUPUESTO" ]; then
                REV="$REV_N ronda(s), sin presupuesto declarado · última $REV_ULTIMO"
            elif [ "$REV_N" -ge "$PRESUPUESTO" ]; then
                REV="ronda $REV_N de $PRESUPUESTO, presupuesto agotado · última $REV_ULTIMO"
            else
                REV="ronda $REV_N de $PRESUPUESTO · última $REV_ULTIMO"
            fi
            # La cifra del tipo, solo cuando dice algo: sin presupuesto, o con otro.
            if [ -n "$TIPO" ] && [ -z "$PRESUPUESTO_TIPO" ]; then
                REV="$REV · tipo $TIPO, que no está en la tabla"
            elif [ -n "$TIPO" ] && [ "${PRESUPUESTO:-0}" -ne "$PRESUPUESTO_TIPO" ]; then
                REV="$REV · tipo $TIPO, la tabla da $PRESUPUESTO_TIPO"
            elif [ -n "$TIPO" ]; then
                REV="$REV · tipo $TIPO"
            fi
            echo "      revisor: $REV"
            if [ "$JUEZ_N" -gt 0 ]; then
                JUEZ="$JUEZ_N ronda(s) · última $JUEZ_ULTIMO"
            elif [ "$JUEZ_INDICADO" = si ]; then
                JUEZ="indicado — $JUEZ_MOTIVO"
            else
                JUEZ="no indicado — $JUEZ_MOTIVO"
            fi
            # Con algo del owner sin contestar, lo primero es eso: `/kit-acepta` no se lanza.
            ESPERA=""
            tareas_del_owner "$c"
            while IFS='|' read -r estado num disp que; do
                [ "$estado" = contestada ] && continue
                ESPERA="${ESPERA:+$ESPERA; }${num:-sin número}${disp:+, en $disp}: ${estado//-/ }"
            done < <(printf '%s' "$OWNER_TAREAS")
            echo "      juez: ${ESPERA:+espera al owner — $ESPERA · }$JUEZ"
            # Lo que pidió el owner a mitad y aún no tiene su cambio; sin nada, no se dice.
            PS_N="$(peticiones_sin_proponer "$c" | grep -c . || true)"
            [ "$PS_N" -eq 0 ] || echo "      para el siguiente: $PS_N sin proponer"
            # Lo que falta comparar con la maqueta lo cuenta `sin_comparar`; aquí se pinta. Si `--cierra`
            # ya la escribió y no hay ronda del visual detrás, la escrita.
            [ -n "$CAPTURAS_DECL" ] || continue
            PARES="$(pares_del_cambio "$c" | grep "^par$US" || true)"
            [ -n "$PARES" ] || continue
            LINEA="$(sin_comparar_escrita "$c")"
            [ -n "$LINEA" ] || LINEA="$(sin_comparar "$c")"
            if [ -z "$LINEA" ]; then
                ronda_visual "$c"
                echo "      visual: comparado (ronda $VIS_N, $VIS_ULTIMO)"
            else
                echo "      visual: $LINEA"
                TRAE="$(printf '%s\n' "$PARES" | awk -F"$US" '$5 != "" && !v[$2]++ { o = $5; sub(/^.*, la trae /, "", o)
                        printf "%s%s por %s", (n++ ? "; " : ""), $2, o } END { if (n) print "" }')"
                [ -z "$TRAE" ] || echo "              ($TRAE)"
            fi
        done < <(printf '%s' "$ACTIVOS")
    fi
fi

# ── Verificación ───────────────────────────────────────────────────────────────────────────────
# El veredicto es el de `--comprueba`, tal cual: firma de este árbol Y de una verificación en
# verde. Mirar solo la huella —como hace el digest— daría «firmada» tras una verificación en rojo.
echo
echo "▶ Verificación"
VEREDICTO="$(bash "$DIR/verifica.sh" --comprueba 2>&1)"
echo "  $VEREDICTO"
M=".agent-kit/verificacion.txt"
if [ -f "$M" ]; then
    echo "  última: $(sed -n 's/^verificado: //p' "$M" | head -1) · $(sed -n 's/^resultado: //p' "$M" | head -1) · rama $(sed -n 's/^rama: //p' "$M" | head -1)"
    # También cuando la firma ya no vale: saber CON QUÉ se verificó la última vez es justo lo
    # que falta cuando el CI dice una cosa y la firma local decía otra.
    TC="$(sed -n 's/^toolchain: //p' "$M" | head -1)"
    LIM="$(sed -n 's/^limites: //p' "$M" | head -1)"
    # Solo si el veredicto no lo trae ya: cuando la firma vale, `--comprueba` lo dice.
    case "$VEREDICTO" in
        *"toolchain: "*) [ -n "$TC" ] && echo "  límites del proyecto: ${LIM:-sin declarar}" ;;
        *) [ -n "$TC" ] && echo "  toolchain: $TC · límites del proyecto: ${LIM:-sin declarar}" ;;
    esac
fi

# La puerta de commit: el hook de git que instala `verifica.sh`. Mismo sitio y misma marca.
HOOKS="$(git rev-parse --git-path hooks 2>/dev/null)"
if [ -n "$(git config --get core.hooksPath)" ] || { [ -e "$HOOKS/pre-commit" ] && ! grep -q "$MARCA_PUERTA" "$HOOKS/pre-commit"; }; then
    if [ -x .agent-kit/pre-commit ]; then
        echo "  puerta de commit: el hook del kit está en .agent-kit/pre-commit y tu pre-commit tiene que llamarlo"
    else
        echo "  puerta de commit: sin instalar — /kit-verifica la escribe"
    fi
elif [ -x "$HOOKS/pre-commit" ]; then
    echo "  puerta de commit: instalada"
else
    echo "  puerta de commit: sin instalar — /kit-verifica la instala"
fi

# El tamaño de las reglas escritas, en una línea: lo mismo que avisa el informe, medido ahora.
LARGAS="$(reglas_sobre_tope "$(valor_kitconf ARQUITECTURA "")")"
NL=$'\n'; LARGAS="${LARGAS//$NL/ · }"
echo "  reglas escritas: ${LARGAS:-ningún fichero medido pasa de su tope}"

# ── Lógica repetida ────────────────────────────────────────────────────────────────────────────
# SIN `--tocados`: aquí se cuentan todos los grupos, también los que ningún cambio en curso toca.
# `FUENTES` sale de `kit.conf` con el mismo valor por defecto que `verifica.sh`.
echo
echo "▶ Lógica repetida, en todo el proyecto"
FUENTES="$(valor_kitconf FUENTES "App Sources Packages")"
# `$FUENTES` sin comillas a propósito: son varios directorios.
# `-I -S`: sin `PYTHON*` ni el `site` del venv del proyecto; el porqué, en `inyecta-contexto.sh`.
RESUMEN="$(python3 -I -S "$DIR/busca-duplicados.py" $FUENTES 2>&1 | grep -E '^(✅|❌|⚠)' | sed 's/:$//')"
if [ -z "$RESUMEN" ]; then
    echo "  no reconozco el resumen del detector: /kit-duplicados lo corre entero"
else
    printf '%s\n' "$RESUMEN" | sed 's/^/  /'
    # Sin nada que mirar no hay lista: el aviso ya dice lo que pasa.
    case "$RESUMEN" in *"no he mirado nada"*) ;; *"❌"*|*"⚠"*) echo "  → la lista, con /kit-duplicados" ;; esac
fi

# ── Versión del kit ────────────────────────────────────────────────────────────────────────────
# La que ha cargado esta conversación, y nada más: actualizar y recargar es cosa de Claude Code
# (auto-update del marketplace y `/reload-plugins`).
echo
VER_KIT="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$DIR/../.claude-plugin/plugin.json" 2>/dev/null | head -1)"
if [ -n "$VER_KIT" ]; then
    echo "▶ Kit: $VER_KIT"
else
    echo "▶ Kit: no encuentro su plugin.json junto a los scripts"
fi

exit 0
