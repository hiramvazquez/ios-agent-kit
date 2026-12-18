#!/usr/bin/env bash
# Qué ha cambiado desde la última revisión — la "rodaja" que toca revisar ahora.
#
# Revisar al final significa revisar el cambio entero, y volver a revisarlo entero en cada
# vuelta: el coste es «tamaño de lo revisado × número de rondas». `tasks.md` YA trocea el
# trabajo; esto solo hace visible dónde acaba la rodaja anterior.
#
# Uso:  rodaja.sh [<ruta-del-cambio>]              qué hay sin revisar de ese cambio
#       rodaja.sh --revisada [<ruta-del-cambio>] GREEN|AMBER|RED
#                              anota la ronda del revisor en el acuerdo, con su informe guardado,
#                              y, salvo con RED, marca este punto como revisado
#       rodaja.sh --juzgada [<ruta-del-cambio>] sí|no|pedido
#                              anota la ronda del juez, con el veredicto de su informe guardado
#       rodaja.sh --cierra [<ruta-del-cambio>]
#                              al cerrar, antes de archivar: escribe en el acuerdo lo que queda
#                              sin revisar desde la marca, y marca este punto
#       rodaja.sh --reinicia                       olvida la marca ("todo sin revisar")
#       rodaja.sh --entregado [<ruta-del-cambio>]
#                              TODO lo que ese cambio ha entregado, ignorando la marca
#
# Sin ruta se usa el único cambio activo. Con varios activos y sin ruta NO se elige: se
# nombran y se pide cuál, porque las tareas y el principio del cambio son de uno concreto.
#
# La rodaja es del cambio que se revisa: no empieza antes de su principio —una marca más
# vieja que eso no se usa— y no vuelca `openspec/`, que es acuerdo: las tareas cerradas ya van
# en su lista, el acuerdo se lee del disco y las specs que deja un archivado no son producto.
#
# LÍMITE DECLARADO: lo commiteado antes de que el cambio empezara no es de esta rodaja, lo
# haya revisado alguien o no. Y un commit ajeno hecho a mitad del cambio sí entra: nada dice
# de quién es cada línea. El principio solo se conoce con la propuesta ya commiteada: sin
# eso, la rodaja va desde la marca, salvo que después se haya commiteado el archivado de otro
# cambio. Entonces empieza en el último, y de lo que hay antes solo dice cuánto quedó sin revisar:
# no es de este cambio. Un commit del propio cambio anterior a ese archivado cuenta como de él.
#
# `--revisada` lee el informe que guardó el hook en `.agent-kit/revisor.txt` (`informes.sh`), y no
# anota la ronda ni mueve la marca si falta, si su sha256 no es el de su cabecera, si su `VERDICT:`
# no es el del argumento o si otra ronda del cambio ya citó su huella. Con `NORMAS` en `kit.conf`,
# tampoco si no responde de cada norma, con un `incumple` sin `fichero:línea` o un `incumple` con
# GREEN, y la ronda lleva `· normas: N, M incumple`. Acaba en `· informe <huella>`. `--juzgada` hace
# lo mismo con `.agent-kit/aceptacion.txt` y escribe la línea del juez, con el veredicto del
# informe.
#
# LÍMITES DECLARADOS del informe: comprueba la forma, no que un `cumple` sea verdad; no sabe de qué
# cambio es el informe; un `no aplica` puede tapar una norma que no se miró; si el proyecto renumera
# sus normas, las rondas viejas citan números viejos. Un `fichero:línea` con espacios en la ruta no
# se reconoce, y la ronda no se anota. Una línea de ronda escrita a mano se cuenta, aunque no cite
# informe. Y para leer `NORMAS` carga `kit.conf`, que ejecuta código del repositorio.
#
# `--cierra` cuenta lo mismo que esa rodaja y lo deja escrito en el acuerdo, y con `CAPTURAS` en
# `kit.conf`, lo que queda sin comparar con la maqueta (`sin_comparar`, `lib-kit.sh`). No decide si
# hacía falta otra pasada: eso lo sabe quien arregló, según si su arreglo cambió lo que hace el código.
# Con un fichero nuevo sin stagear se niega: la marca no lo guardaría. Y con una `- Para el
# siguiente:` sin su cambio (`peticiones_sin_proponer`): archivado, nadie la volvería a leer.
#
# `--entregado` es para el juez de aceptación: juzga el cambio entero contra el acuerdo, así
# que la marca no le sirve, y no puede usar `git diff main...HEAD`, que está VACÍO cuando se
# le invoca porque el commit es posterior al juicio. Su salida sí incluye `openspec/`.
set -uo pipefail

# `$DIR` antes del `cd`: después, una invocación relativa desde un subdirectorio ya no
# encontraría la lib.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

# Se comprueba la RESOLUCIÓN, no el `cd`: `cd ""` devuelve 0 en bash, y este script seguiría
# hasta `mkdir -p .agent-kit` en el directorio donde estuvieras.
RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git"; exit 1; }
cd "$RAIZ" || exit 1

ESTADO=".agent-kit"; mkdir -p "$ESTADO"
MARCA="$ESTADO/.ultima-revision"
TAREAS="$ESTADO/.ultima-revision-tareas"

# `git stash create` fabrica un objeto commit con el árbol actual SIN tocar índice ni
# working tree ni la pila de stash: "guarda dónde estoy" sin obligar a commitear cada tarea.
instantanea() { git stash create 2>/dev/null | head -1; }

# marca_aqui [<cambio>] — pone la marca en este punto, con la lista de tareas del cambio. La usan
# `--revisada` y `--cierra`: una sola manera de decir «la próxima rodaja empieza aquí».
marca_aqui() {
    local s; s="$(instantanea)"; [ -z "$s" ] && s="$(git rev-parse HEAD)"
    echo "$s" > "$MARCA"
    [ -n "${1:-}" ] && cp "$1/tasks.md" "$TAREAS" 2>/dev/null
    return 0
}

# lee_informe <nombre> <quién> — el informe que guardó el hook en `.agent-kit/<nombre>.txt`: deja su
# cuerpo en INF_TXT y los 8 primeros de su sha256 en INF_HUELLA. Si falta, o si su sha256 no es el
# de su cabecera, dice por qué y sale con 1.
lee_informe() {
    local f="$ESTADO/$1.txt" res
    if [ ! -f "$f" ]; then
        echo "❌ no hay informe del $2 en $RAIZ/$f: no se anota ni se marca nada."
        echo "   Lo guarda un hook de Claude Code al terminar el agente, en el repositorio donde se abrió"
        echo "   la sesión. Si la sesión es de otro repositorio, ábrela en este y vuelve a lanzar al $2."
        return 1
    fi
    res="$(python3 -I -S -c '
import hashlib, re, sys
with open(sys.argv[1], encoding="utf-8", newline="") as fh:
    cab, sep, cuerpo = fh.read().partition("\n\n")
m = re.search(r"^sha256: ([0-9a-f]{64})$", cab, re.M)
if not sep or not m or hashlib.sha256(cuerpo.encode("utf-8")).hexdigest() != m.group(1):
    sys.exit(1)
sys.stdout.write(m.group(1)[:8] + "\n" + cuerpo)
' "$f" 2>/dev/null)" || {
        echo "❌ el informe de $RAIZ/$f no es el que guardó el hook: su sha256 no es el de su cabecera."
        echo "   No se anota ni se marca nada. Vuelve a lanzar al $2."
        return 1
    }
    INF_HUELLA="${res%%$'\n'*}"
    INF_TXT="${res#*$'\n'}"
}

# ya_citado <fichero de rondas> <expresión de la línea> <quién> — sale con 1, diciendo cuál, si una
# ronda anotada ya cita la huella de este informe: sería el de una pasada anterior.
ya_citado() {
    local l
    l="$(grep -E "$2" "$1" 2>/dev/null | grep -F "· informe $INF_HUELLA" | head -1)"
    [ -z "$l" ] && return 0
    echo "❌ el informe guardado (huella $INF_HUELLA) ya lo citó otra ronda: «${l#- }»."
    echo "   Es el de una pasada anterior. No se anota ni se marca nada: vuelve a lanzar al $3."
    return 1
}

# comprueba_informe <normas> — el informe de INF_TXT responde de cada norma de la lista que da
# `normas_del_proyecto`: una línea `<número> · cumple|incumple|no aplica`, con `fichero:línea` en
# cada `incumple`, y ningún `incumple` con GREEN. Si no, dice qué falta y sale con 1. Si sí, deja
# `NORMAS_N` y `NORMAS_INCUMPLE`. Mira la forma, no la verdad: un `cumple` no se comprueba.
comprueba_informe() {
    local txt="$INF_TXT" nums res faltan sinsitio
    nums="$(printf '%s\n' "$1" | sed -nE 's/^([A-Z]{1,3}[0-9]+) · .*/\1/p' | tr '\n' ' ')"
    # Por cada número, la primera línea del informe que lo empieza: `R1 · …`, con o sin `- `, `**` o
    # comillas invertidas.
    res="$(printf '%s\n' "$txt" | awk -v nums="$nums" '
        BEGIN { n = split(nums, L, " ") }
        {
            l = $0; gsub(/`|\*\*/, "", l); sub(/^[ \t]*([-*][ \t]+)?/, "", l)
            for (i = 1; i <= n; i++) {
                if (L[i] == "" || (L[i] in visto) || !match(l, "^" L[i] "[ \t]*·[ \t]*")) continue
                r = substr(l, RLENGTH + 1)
                if (r ~ /^incumple/) {
                    visto[L[i]] = "incumple"
                    if (r !~ /^incumple[ \t]*·[ \t]*[^ \t]+:[0-9]+/) print "sinsitio " L[i]
                } else if (r ~ /^(cumple|no aplica)/) visto[L[i]] = "ok"
            }
        }
        END {
            for (i = 1; i <= n; i++) if (L[i] != "") { t++; if (!(L[i] in visto)) print "falta " L[i]; else if (visto[L[i]] == "incumple") m++ }
            print "cuenta " t + 0 " " m + 0
        }')"
    faltan="$(printf '%s\n' "$res" | sed -n 's/^falta //p' | paste -sd, - | sed 's/,/, /g')"
    sinsitio="$(printf '%s\n' "$res" | sed -n 's/^sinsitio //p' | paste -sd, - | sed 's/,/, /g')"
    NORMAS_N="$(printf '%s\n' "$res" | sed -n 's/^cuenta \([0-9]*\) .*/\1/p')"
    NORMAS_INCUMPLE="$(printf '%s\n' "$res" | sed -n 's/^cuenta [0-9]* \([0-9]*\)$/\1/p')"
    if [ -z "$NORMAS_N" ] || [ -z "$NORMAS_INCUMPLE" ]; then
        echo "❌ no se pudo leer el informe del revisor: la ronda no se anota ni se marca."
        return 1
    fi
    if [ -n "$faltan" ] || [ -n "$sinsitio" ] || { [ "$VEREDICTO" = GREEN ] && [ "$NORMAS_INCUMPLE" -gt 0 ]; }; then
        echo "❌ el informe del revisor no responde de cada norma como se pide: la ronda no se anota ni se marca."
        [ -n "$faltan" ] && echo "   Sin línea «<número> · cumple|incumple|no aplica»: $faltan."
        [ -n "$sinsitio" ] && echo "   Un «incumple» sin su fichero:línea: $sinsitio."
        [ "$VEREDICTO" = GREEN ] && [ "$NORMAS_INCUMPLE" -gt 0 ] \
            && echo "   GREEN con $NORMAS_INCUMPLE norma(s) incumplida(s): lo que mete la rodaja y la incumple es AMBER como mínimo."
        return 1
    fi
    return 0
}

MODO="rodaja"

CAMBIO_PEDIDO=""
VEREDICTO=""
COMPORTAMIENTO=""

case "${1:-}" in
--entregado) MODO="entregado"; CAMBIO_PEDIDO="${2:-}" ;;
--cierra) MODO="cierra"; CAMBIO_PEDIDO="${2:-}" ;;
--revisada)
    # El veredicto y la ruta, en cualquier orden: lo que sea GREEN, AMBER o RED es el veredicto.
    MODO="revisada"; shift
    while [ $# -gt 0 ]; do
        case "$1" in
            GREEN|AMBER|RED) VEREDICTO="$1" ;;
            --informe)
                echo "❌ --informe ya no existe: el informe del revisor lo guarda un hook en .agent-kit/revisor.txt"
                echo "   al terminar el agente, y --revisada lo lee de ahí. Marca sin él:"
                echo "     rodaja.sh --revisada <ruta-del-cambio> GREEN|AMBER|RED"
                exit 1 ;;
            "") ;;
            *) CAMBIO_PEDIDO="$1" ;;
        esac
        shift
    done ;;
--juzgada)
    # La ruta y qué pasó con el comportamiento, en cualquier orden. El veredicto no se pasa: es el
    # del informe del juez.
    MODO="juzgada"; shift
    while [ $# -gt 0 ]; do
        case "$1" in
            sí|si) COMPORTAMIENTO="sí" ;;
            no) COMPORTAMIENTO="no" ;;
            pedido) COMPORTAMIENTO="se pidió y no se hizo" ;;
            "") ;;
            */*) CAMBIO_PEDIDO="$1" ;;
            *)
                [ -d "$1" ] || { echo "❌ «$1» no es sí, no ni pedido: es lo que hicieron tus arreglos con el comportamiento."; exit 1; }
                CAMBIO_PEDIDO="$1" ;;
        esac
        shift
    done ;;
--reinicia)
    rm -f "$MARCA" "$TAREAS"; echo "✅ marca olvidada: todo vuelve a contar como sin revisar."
    exit 0 ;;
*) CAMBIO_PEDIDO="${1:-}" ;;
esac

# De QUÉ cambio se habla: el que dice quien invoca, o el único activo. Se resuelve antes de
# imprimir nada y antes de tocar la marca.
cambio_activo; ACT="$ACTIVO"
if [ -n "$CAMBIO_PEDIDO" ]; then
    CAMBIO_PEDIDO="${CAMBIO_PEDIDO%/}"
    [ -d "$CAMBIO_PEDIDO" ] || { echo "❌ no existe el cambio «${CAMBIO_PEDIDO}»"; exit 1; }
    # Y que sea un cambio, no un directorio cualquiera.
    [ -f "$CAMBIO_PEDIDO/proposal.md" ] || {
        echo "❌ «${CAMBIO_PEDIDO}» no parece un cambio: no tiene proposal.md"; exit 1; }
    ACT="$CAMBIO_PEDIDO"
elif [ "$ACTIVOS_N" -gt 1 ]; then
    echo "❌ hay $ACTIVOS_N cambios activos y nadie ha dicho cuál. Repite la orden con su ruta:"
    printf '%s' "$ACTIVOS" | sed 's/^/     /'
    exit 1
fi

if [ "$MODO" = cierra ] && [ -z "$ACT" ]; then
    echo "❌ no hay ningún cambio activo que cerrar. Repite la orden con su ruta:"
    echo "     rodaja.sh --cierra <ruta-del-cambio>"
    exit 1
fi

# La ronda del juez: su línea la escribe este script, con el veredicto del informe que guardó el
# hook y el comportamiento que dice quien lo invocó. Nunca el sub-agente juez.
if [ "$MODO" = juzgada ]; then
    if [ -z "$ACT" ] || [ -z "$COMPORTAMIENTO" ]; then
        echo "❌ la ronda del juez necesita su cambio y qué pasó con el comportamiento. Anótala así:"
        echo "     rodaja.sh --juzgada ${ACT:-<ruta-del-cambio>} sí|no|pedido"
        echo "   sí: algún arreglo cambió lo que hace el código; no: ninguno; pedido: el juez lo pidió y no se hizo."
        exit 1
    fi
    lee_informe aceptacion juez || exit 1
    V="$(printf '%s\n' "$INF_TXT" | sed -nE 's/^[[:space:]*`]*VERDICT:[[:space:]*`]*(ACUERDO-ROTO|ACEPTADO|DEVUELTO).*/\1/p' | tail -1)"
    if [ -z "$V" ]; then
        echo "❌ el informe del juez no trae «VERDICT: ACEPTADO|DEVUELTO|ACUERDO-ROTO»: no se anota nada."
        exit 1
    fi
    F="$(fichero_rondas "$ACT")"
    ya_citado "$F" "$RE_RONDA_JUEZ" juez || exit 1
    rondas_cambio "$ACT"
    N=$((JUEZ_N + 1))
    anota "$F" "- Ronda $N del juez: $V · comportamiento: $COMPORTAMIENTO · informe $INF_HUELLA"
    echo "📝 ronda $N del juez anotada en $F: $V"
    exit 0
fi

# Marcar es cerrar una ronda del revisor, y una ronda sin veredicto no se puede contar. Se mira
# DESPUÉS de resolver el cambio: con varios activos y sin ruta, el error es ese.
if [ "$MODO" = revisada ]; then
    if [ -z "$VEREDICTO" ]; then
        echo "❌ falta el veredicto del revisor: la ronda no se puede contar sin él. Marca así:"
        echo "     rodaja.sh --revisada ${ACT:-<ruta-del-cambio>} GREEN|AMBER|RED"
        exit 1
    fi
    # La ronda va con el informe que guardó el hook: su veredicto es el del argumento, no lo citó
    # otra ronda y, con `NORMAS`, responde de cada norma. Si algo falla, ni se anota ni se marca.
    lee_informe revisor revisor || exit 1
    v="$(printf '%s\n' "$INF_TXT" | sed -nE 's/^[[:space:]*`]*VERDICT:[[:space:]*`]*(GREEN|AMBER|RED).*/\1/p' | tail -1)"
    if [ "$v" != "$VEREDICTO" ]; then
        echo "❌ el informe dice «VERDICT: ${v:-ninguno}» y la ronda se marca $VEREDICTO: la ronda no se anota ni se marca."
        exit 1
    fi
    [ -z "$ACT" ] || ya_citado "$(fichero_rondas "$ACT")" "$RE_RONDA_REVISOR" revisor || exit 1
    SUFIJO=""
    LISTA="$(normas_del_proyecto 2>&1)"; NCOD=$?
    if [ "$NCOD" -ne 4 ]; then
        if [ "$NCOD" -ne 0 ]; then
            echo "❌ kit.conf declara NORMAS y no se pueden listar: la ronda no se anota ni se marca."
            printf '%s\n' "$LISTA"
            exit 1
        fi
        comprueba_informe "$LISTA" || exit 1
        SUFIJO=" · normas: $NORMAS_N, $NORMAS_INCUMPLE incumple"
    fi
    # La ronda se anota en el acuerdo, donde la lee cualquiera y viaja al archivo con el cambio.
    # La escribe este script, que invoca quien orquesta: nunca el sub-agente revisor.
    if [ -n "$ACT" ]; then
        F="$(fichero_rondas "$ACT")"
        rondas_cambio "$ACT"
        N=$((REV_N + 1))
        anota "$F" "- Ronda $N del revisor: $VEREDICTO · acuerdo $(huella_acuerdo "$ACT")$SUFIJO · informe $INF_HUELLA"
        echo "📝 ronda $N del revisor anotada en $F: $VEREDICTO"
        # El tipo sugiere la cifra y no la supone: sin línea de presupuesto no se cuenta contra nada.
        if [ -z "$PRESUPUESTO" ] && [ -n "$PRESUPUESTO_TIPO" ]; then
            echo "   sin presupuesto declarado. Su tipo, $TIPO, da $PRESUPUESTO_TIPO en la tabla de rondas del kit:"
            echo "   escríbelo en el acuerdo como «- Presupuesto del revisor: $PRESUPUESTO_TIPO rondas»."
        elif [ -z "$PRESUPUESTO" ]; then
            echo "   sin presupuesto declarado: escríbelo en el acuerdo como «- Presupuesto del revisor: N rondas»."
            [ -z "$TIPO" ] || echo "   su tipo, «${TIPO}», no está en la tabla de rondas del kit (docs/FLUJO.md)."
        elif [ "$N" -lt "$PRESUPUESTO" ]; then
            echo "   ronda $N de $PRESUPUESTO."
        else
            echo "⚠️  ronda $N de $PRESUPUESTO: presupuesto agotado. Para y decide el owner: otra ronda,"
            echo "   partir el cambio, o archivar con la deuda escrita en el acuerdo."
        fi
        # Solo en la 1: después, un presupuesto distinto suele ser decisión del owner.
        if [ "$N" -eq 1 ] && [ -n "$PRESUPUESTO" ] && [ -n "$PRESUPUESTO_TIPO" ] \
            && [ "$PRESUPUESTO" -ne "$PRESUPUESTO_TIPO" ]; then
            echo "   su tipo, $TIPO, da $PRESUPUESTO_TIPO en la tabla de rondas del kit: si no lo decidió el owner,"
            echo "   corrige la línea de presupuesto."
        fi
    fi
    # Con RED no se marca: lo que el revisor rechazó tiene que volver a entrar en la rodaja.
    if [ "$VEREDICTO" = RED ]; then
        echo "🔴 RED: la marca no se mueve. Arregla y vuelve a pasar: lo rechazado sigue en la rodaja."
        exit 0
    fi
    marca_aqui "$ACT"
    echo "✅ punto marcado como revisado. La próxima rodaja empieza aquí."
    exit 0
fi

principio_cambio "$ACT"

DESDE=""
MARCA_VIEJA=0
SIN_MARCA=0
if [ "$MODO" = entregado ]; then
    DESDE="$SUELO"
else
    [ -f "$MARCA" ] && DESDE="$(cat "$MARCA")"
    if [ -n "$DESDE" ] && ! git cat-file -e "$DESDE" 2>/dev/null; then
        # El objeto de `stash create` no está anclado por ninguna referencia: un `gc` puede
        # llevárselo. Si pasa, se dice y se revisa todo, que es el lado seguro.
        if [ -n "$SUELO" ]; then echo "⚠️  la marca anterior ya no existe (git gc). Se revisa todo el cambio."
        else echo "⚠️  la marca anterior ya no existe (git gc). Se revisa desde HEAD."; fi
        DESDE=""
    fi
    # La marca solo vale si es del cambio o posterior: si su principio NO es ancestro de la
    # marca, la marca es de antes —o de otra rama— y lo que hay en medio no es de esta rodaja.
    # Sin principio conocido —la propuesta aún sin commitear— la marca se respeta: descartarla
    # dejaría fuera lo commiteado desde entonces, y eso no lo volvería a ver nadie.
    if [ -n "$DESDE" ] && [ -n "$SUELO" ] \
        && ! git merge-base --is-ancestor "$SUELO" "$DESDE" 2>/dev/null; then
        DESDE="$SUELO"
        MARCA_VIEJA=1
    fi
    # Sin marca y con el principio conocido, todo el cambio está sin revisar: desde HEAD se
    # quedaría fuera lo que ya se commiteó, y `--cierra` daría un «nada» sobre código sin ver.
    if [ -z "$DESDE" ] && [ -n "$SUELO" ]; then
        DESDE="$SUELO"
        SIN_MARCA=1
    fi
fi

# Sin principio conocido, la marca puede ser de otro cambio que ya se archivó. Lo que commiteó
# después de ella no es de esta rodaja: empieza en su archivado, y se dice cuánto quedó sin ver.
# El archivado se reconoce por el commit que añade su `proposal.md` bajo `archive/`; sin
# `--no-renames`, un cambio commiteado antes y movido después contaría como renombrado.
ARCHIVADOS=""; SIN_REVISAR_N=0; SIN_REVISAR_F=""
# Lo que no es producto: el acuerdo y el estado del kit. La misma frontera que la firma
# (`huella_diff`), para la rodaja, para lo que quedó sin revisar y para `--cierra`. `.claude/` sí
# es producto cuando está en git: sus permisos y sus hooks también se revisan.
PRODUCTO=(. ':(exclude)openspec' ':(exclude).agent-kit')

# lineas <desde> [<hasta>] — las líneas añadidas y borradas, por `--numstat`: así cuentan también
# las que empiezan por `-` o `+` y las vacías. Un binario cuenta 0. Lo entregado, sin frontera.
lineas() {
    if [ "$MODO" = entregado ]; then git diff --numstat "$@" 2>/dev/null
    else git diff --numstat "$@" -- "${PRODUCTO[@]}" 2>/dev/null; fi \
        | awk '$1 != "-" { n += $1 + $2 } END { print n + 0 }'
}
if [ "$MODO" != entregado ] && [ -n "$ACT" ] && [ -z "$SUELO" ] && [ -n "$DESDE" ]; then
    ARCHIVO='openspec/changes/archive/*/proposal.md'
    ULTIMO="$(git log --no-renames --diff-filter=A --format=%H "$DESDE..HEAD" -- ":(glob)$ARCHIVO" 2>/dev/null | head -1)"
    if [ -n "$ULTIMO" ]; then
        ARCHIVADOS="$(git log --no-renames --diff-filter=A --format= --name-only "$DESDE..$ULTIMO" \
                          -- ":(glob)$ARCHIVO" 2>/dev/null \
                      | sed -n 's|^openspec/changes/archive/\([^/]*\)/proposal\.md$|\1|p' | sort -u | tr '\n' ' ')"
        SIN_REVISAR_N="$(lineas "$DESDE" "$ULTIMO")"
        SIN_REVISAR_F="$(git diff --name-only "$DESDE" "$ULTIMO" -- "${PRODUCTO[@]}" | tr '\n' ' ')"
        DESDE="$ULTIMO"
    fi
fi

if [ "$MODO" = cierra ]; then
    :   # al cerrar no se enseña nada: se cuenta y se anota, más abajo
elif [ "$MODO" = entregado ] && [ -n "$ACT" ]; then
    # El juez recorre la lista, no el diff: el diff enseña lo que se hizo y solo la lista
    # enseña lo que falta. Por eso aquí van las dos, y las pendientes se nombran.
    if [ ! -f "$ACT/tasks.md" ]; then
        echo "SIN tasks.md en ${ACT##*/}: este cambio no lleva lista de tareas."
    else
        echo "TAREAS CERRADAS EN ESTE CAMBIO:"
        grep '^- \[x\]' "$ACT/tasks.md" 2>/dev/null | sed 's/^/   /'
        SIN_CERRAR="$(grep '^- \[ \]' "$ACT/tasks.md" 2>/dev/null)"
        if [ -n "$SIN_CERRAR" ]; then
            echo
            echo "TAREAS SIN CERRAR — míralas antes de dictaminar:"
            printf '%s\n' "$SIN_CERRAR" | sed 's/^/   /'
        fi
    fi
    echo
elif [ -n "$ACT" ] && [ -f "$TAREAS" ] && [ "$MARCA_VIEJA" -eq 0 ] && [ "$SIN_MARCA" -eq 0 ]; then
    NUEVAS="$(diff <(grep '^- \[x\]' "$TAREAS" 2>/dev/null) <(grep '^- \[x\]' "$ACT/tasks.md" 2>/dev/null) \
              | grep '^>' | sed 's/^> /   /')"
    if [ -n "$NUEVAS" ]; then
        echo "TAREAS CERRADAS DESDE LA ÚLTIMA REVISIÓN:"
        printf '%s\n' "$NUEVAS"
        echo
    fi
elif [ -n "$ACT" ]; then
    echo "TAREAS DEL CAMBIO (primera revisión: ninguna marca de este cambio):"
    grep '^- \[x\]' "$ACT/tasks.md" 2>/dev/null | sed 's/^/   /'
    echo
fi

# diferencia <desde> — la rodaja no vuelca `openspec/`, ni los cambios ni las specs que deja un
# archivado: es acuerdo, no producto, y la misma frontera que la firma. Tampoco `.agent-kit/`, el
# estado del kit. Lo entregado sí: el juez compara contra el acuerdo y su salida no se toca.
diferencia() {
    if [ "$MODO" = entregado ]; then git diff "$1"
    else git diff "$1" -- "${PRODUCTO[@]}"; fi
}

if [ -n "$DESDE" ]; then
    D="$(diferencia "$DESDE")"
    ORIGEN="desde la última revisión"
    [ "$MARCA_VIEJA" -eq 1 ] && ORIGEN="desde el principio de este cambio: la marca era anterior a él"
    [ "$SIN_MARCA" -eq 1 ] && ORIGEN="desde el principio de este cambio: no hay ninguna revisión marcada"
    [ -n "$ARCHIVADOS" ] && ORIGEN="desde el archivado de ${ARCHIVADOS% }, posterior a la última revisión"
    [ "$MODO" = entregado ] && ORIGEN="el cambio entero, desde antes de su propuesta"
else
    D="$(diferencia HEAD)"
    ORIGEN="desde HEAD (nada revisado todavía en esta rama)"
    [ "$MODO" = entregado ] && ORIGEN="el cambio entero, todavía sin commitear"
fi

# Los ficheros NUEVOS sin trackear no salen en ningún `git diff`, y en un cambio que crea
# código son justamente todo el cambio. Se añaden aparte, sin tocar el índice: un
# `git add -N` deja entradas intent-to-add que rompen el `git stash create` de la marca.
#
# Consecuencia asumida: un fichero que siga sin trackear aparece entero en CADA rodaja
# hasta que se stagee. Se repite trabajo, no se pierde.
NUEVOS=""
NUEVOS_F=""
NUEVOS_N=0
CLAUDE_F=""
HAY_NUEVOS=0
OMITIDOS=""
while IFS= read -r nuevo; do
    [ -n "$nuevo" ] || continue
    # Un `.claude/` sin trackear es estado de herramientas, y `.agent-kit/` es la marca que deja
    # este mismo script: ninguno es código del proyecto, y no están en el .gitignore de todos los
    # proyectos. Un `.claude/` que está en git sí entra, por el diff. Los sin trackear se apuntan
    # para que `--cierra` los nombre en vez de decir «nada».
    case "$nuevo" in
        .claude/*|*/.claude/*) CLAUDE_F="${CLAUDE_F}${nuevo} "; continue ;;
        .agent-kit/*) continue ;;
    esac
    # El acuerdo tampoco entra en la rodaja (ver `diferencia`).
    if [ "$MODO" != entregado ]; then
        case "$nuevo" in openspec/*) continue ;; esac
    fi

    LINEAS="$(wc -l < "$nuevo" 2>/dev/null || echo 0)"
    NUEVOS_N=$((NUEVOS_N + LINEAS)); NUEVOS_F="${NUEVOS_F}${nuevo} "
    if [ "$LINEAS" -gt 1500 ]; then
        # Un fichero enorme sin trackear no se inlinea: se nombra. Volcarlo entero empuja
        # fuera de la ventana justamente lo que hay que mirar.
        OMITIDOS="${OMITIDOS}   $nuevo ($LINEAS líneas — léelo directamente)"$'\n'
        HAY_NUEVOS=1
        continue
    fi

    TROZO="$(git diff --no-index /dev/null "$nuevo" 2>/dev/null || true)"
    [ -n "$TROZO" ] && HAY_NUEVOS=1
    NUEVOS="${NUEVOS}${TROZO}"$'\n'
done < <(git ls-files --others --exclude-standard)

if [ -n "$OMITIDOS" ]; then
    NUEVOS="${NUEVOS}"$'\n'"FICHEROS NUEVOS DEMASIADO GRANDES PARA VOLCARLOS AQUÍ:"$'\n'"${OMITIDOS}"
fi

# Bandera puesta en el bucle, y no un `${NUEVOS//[[:space:]]/}` al final: esa sustitución de
# patrones sobre el diff entero tarda MINUTOS en bash en cuanto pasa de unas decenas de KB.
if [ "$HAY_NUEVOS" -eq 1 ]; then
    D="${D}"$'\n'"${NUEVOS}"
fi

N=$(( $(lineas "${DESDE:-HEAD}") + NUEVOS_N ))

# Salta por ficheros, no por líneas: un renombrado o un cambio de modo no tiene ninguna.
if [ -n "$SIN_REVISAR_F" ]; then
    echo "⚠️  ${ARCHIVADOS% }, archivado después de la última revisión, dejó sin revisar $SIN_REVISAR_N líneas,"
    echo "   que no entran en esta rodaja: ${SIN_REVISAR_F% }"
    echo
fi

if [ "$MODO" = cierra ]; then
    # Un `.claude/` sin trackear puede ser un ajuste local, que no se commitea: se nombra y no se
    # cuenta. Si es del cambio, hay que stagearlo para que cuente.
    if [ -n "$CLAUDE_F" ]; then
        echo "⚠️  sin trackear en .claude/, que no se cuenta: ${CLAUDE_F% }."
        echo "   Si es del cambio, stagéalo y vuelve a cerrar."
    fi
    # La marca es un `git stash create`, que no guarda lo que no está en el índice: un fichero
    # nuevo sin stagear seguiría pendiente después de cerrar, y el cambio siguiente lo avisaría.
    if [ -n "$NUEVOS_F" ]; then
        echo "❌ hay ficheros nuevos sin stagear: ${NUEVOS_F% }."
        echo "   La marca no guarda lo que no está en el índice. Si son del cambio, stagéalos —como"
        echo "   pide /kit-verifica antes de firmar—; si no, apártalos. Después, vuelve a cerrar."
        echo "   No se ha escrito nada."
        exit 1
    fi
    PETICIONES="$(peticiones_sin_proponer "$ACT")"
    if [ -n "$PETICIONES" ]; then
        echo "❌ lo que pidió el owner a mitad no tiene todavía su cambio:"
        printf '%s\n' "$PETICIONES" | sed 's/^/     /'
        echo "   Propón cada una como cambio nuevo, con «- Pedido a mitad de: ${ACT##*/} · <fecha>»,"
        echo "   y deja en su línea «→ <cambio nuevo>», un cambio que exista, activo o archivado."
        echo "   Después, vuelve a cerrar."
        echo "   No se ha escrito nada."
        exit 1
    fi
    F="$(fichero_rondas "$ACT")"
    # La misma cuenta que enseñaron el juez y `estado.sh`, hecha ahora: si alguien comparó en medio,
    # la escrita es la de este momento.
    # Si ya está escrita y nada la ha comparado después, no se repite.
    SC="$(sin_comparar "$ACT")"
    [ -n "$SC" ] && [ "$SC" = "$(sin_comparar_escrita "$ACT")" ] && SC=""
    if [ -z "$D" ]; then
        [ -n "$SC" ] || { echo "✅ nada sin revisar $ORIGEN: no se escribe nada en el acuerdo."; exit 0; }
        echo "✅ nada sin revisar $ORIGEN."
        anota "$F" "$SC"
        echo "📝 anotado en $F: $SC"
        exit 0
    fi
    FICHEROS="$(git diff --name-only "${DESDE:-HEAD}" -- "${PRODUCTO[@]}" | LC_ALL=C sort -u | paste -sd, - | sed 's/,/, /g')"
    anota "$F" "- Sin revisar al cerrar: $N líneas · $FICHEROS"
    [ -z "$SC" ] || anota "$F" "$SC"
    marca_aqui "$ACT"
    echo "📝 anotado en $F: $N líneas sin revisar ($ORIGEN) · $FICHEROS"
    [ -z "$SC" ] || echo "📝 anotado en $F: $SC"
    echo "   La marca queda en este punto: el cambio siguiente no las arrastra, y una rodaja ahora sale"
    echo "   vacía. Por eso la pasada de un arreglo que cambió lo que hace el código va ANTES de cerrar."
    exit 0
fi

if [ -z "$D" ]; then
    if [ "$MODO" = entregado ]; then
        # Que el juez lo vea escrito y pare: un veredicto sobre una entrada vacía no es falso,
        # es incomprobable.
        echo "NADA ENTREGADO: no hay ni una línea de cambio ($ORIGEN)."
        echo "No hay nada que juzgar. Dilo y para."
    else
        echo "Nada nuevo que revisar $ORIGEN."
    fi
    exit 0
fi

if [ "$MODO" = entregado ]; then
    echo "LO ENTREGADO POR ESTE CAMBIO ($ORIGEN): $N líneas"
else
    echo "RODAJA A REVISAR ($ORIGEN): $N líneas de cambio"
fi
if [ "$MODO" = rodaja ] && [ "$N" -gt 400 ]; then
    cat <<'GORDA'

⚠️  Esta rodaja ya es un cambio entero, no una tarea. Se puede revisar igual, pero el
   hallazgo llegará tarde y caro. Si quedan tareas por cerrar, revisa ahora lo que hay y
   marca (`rodaja.sh --revisada <ruta> <VEREDICTO>`) al recibir el
   veredicto: la siguiente será pequeña.
GORDA
fi
echo
printf '%s\n' "$D"
