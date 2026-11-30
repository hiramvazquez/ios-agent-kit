#!/usr/bin/env bash
# Verifica el proyecto y FIRMA que la verificación corrió contra ESTE diff.
#
# El marker liga el resultado a una foto del árbol de trabajo —la que hace git con
# `write-tree`—, salvo `openspec/` y `.agent-kit/`. Tocar el árbol después de firmar invalida
# la firma; stagear lo que ya se verificó, no. Que el índice no lleve otra cosa se comprueba
# aparte, con `indice_divergente`. Las dos, en `huella_diff` (`lib-kit.sh`).
#
# Sin esto, "los tests pasan" es una afirmación sobre un árbol que pudo cambiar después de
# correrlos — el fallo de proceso más común y el que menos rastro deja.
#
# Los comandos concretos NO viven aquí: los pone cada proyecto en `kit.conf`.
#
# LÍMITE DECLARADO: ese `kit.conf` se CARGA con `.`, así que verificar ejecuta código del
# repositorio en el que estés. Es la única forma de que cada proyecto declare sus propios
# pasos. Sobre un repositorio clonado de fuera, `kit.conf` es código que nadie ha leído.
#
# Uso:  verifica.sh              verifica y firma
#       verifica.sh --informe    imprime el último informe, sin volver a correr
#       verifica.sh --comprueba  ¿hay firma válida para este árbol? (exit 1 si no)
set -uo pipefail

# `$DIR` se resuelve ANTES del `cd`: después, una invocación relativa desde un subdirectorio
# ya no encontraría la lib.
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git"; exit 1; }
cd "$RAIZ" || exit 1

CONF="$RAIZ/kit.conf"
ESTADO="$RAIZ/.agent-kit"
MARKER="$ESTADO/verificacion.txt"

# Los dos modos de abajo solo LEEN, y no crean `.agent-kit/`: una pregunta no puede dejar un
# directorio en un repositorio que nunca pidió el kit. Lo crea verificar.
case "${1:-}" in
--informe)
    [ -f "$MARKER" ] && cat "$MARKER" || echo "sin informe: nadie ha corrido verifica todavía"
    exit 0 ;;
--comprueba)
    # TRES condiciones, no una: la firma tiene que ser de este árbol, de una verificación que
    # salió VERDE, y el índice no puede llevar contenido distinto del árbol firmado. Con solo
    # la huella, un marker de una corrida en rojo valdría; sin la tercera, stagear contenido y
    # devolver el fichero a `HEAD` deja la huella igual y el commit se lleva el índice.
    [ -f "$MARKER" ] || { echo "❌ nada verificado todavía"; exit 1; }
    # El código de salida de la foto se mira SIEMPRE: si no se puede fotografiar el árbol, no
    # hay con qué comparar, y dar eso por válido es abrir la puerta.
    HUELLA="$(huella_diff)" \
        || { echo "❌ no se pudo fotografiar el árbol — sin eso no hay firma que valga"; exit 1; }
    firma_dice "$MARKER" "diff: $HUELLA" \
        || { echo "❌ la firma es de OTRO diff — vuelve a verificar"; exit 1; }
    firma_dice "$MARKER" "resultado: verde" \
        || { echo "❌ la última verificación salió en ROJO — arréglalo y vuelve a verificar"; exit 1; }
    DIV="$(indice_divergente)"
    [ -z "$DIV" ] || {
        echo "❌ el índice lleva contenido que NO es el árbol verificado:"
        printf '%s\n' "$DIV" | sed 's/^/     /'
        echo "   stagea el árbol o vuelve a verificar: se commitea el índice, no el árbol."
        exit 1; }
    # El alcance sale del marker, no de detectarlo otra vez: lo que importa es con qué se
    # FIRMÓ. Una firma sin ese campo responde sin él.
    TC="$(sed -n 's/^toolchain: //p' "$MARKER" | head -1)"
    echo "✅ firma válida para este árbol${TC:+ · toolchain: $TC}"; exit 0
    ;;
esac
mkdir -p "$ESTADO"
limpia_copias_viejas

if [ ! -f "$CONF" ]; then
    cat >&2 <<'AYUDA'
❌ falta kit.conf en la raíz del proyecto.

   Es el ÚNICO fichero que el kit necesita que escribas. Define qué significa
   "verificado" aquí — build y tests de este proyecto — y dónde vive el código.

   Créalo con /kit-init, o copia plantillas/kit.conf.ejemplo del kit.
AYUDA
    exit 3   # "no pude mirar", que no es lo mismo que "está mal"
fi

# Se firma el árbol, así que lo verificado y lo firmado son lo mismo; pero con cambios sin
# stagear se puede commitear un SUBCONJUNTO de lo verificado, y ese subconjunto no se ha
# probado solo. Avisa y lo deja escrito en el informe; no bloquea.
SUCIO="$( { git diff --name-only
            git --no-literal-pathspecs ls-files --others --exclude-standard -- ':(top)' ':(top,exclude).agent-kit/'
          } 2>/dev/null | sort -u )"

FALLOS=0
INFORME=""
paso() {  # paso "<nombre>" <comando...>   ← lo usa kit.conf
    local n="$1"; shift
    printf '▶ %s\n' "$n"
    if out=$("$@" 2>&1); then
        INFORME="${INFORME}✅ ${n}"$'\n'
    else
        INFORME="${INFORME}❌ ${n}"$'\n'"$(printf '%s\n' "$out" | tail -15)"$'\n'
        FALLOS=$((FALLOS+1))
    fi
}

FUENTES="$FUENTES_POR_DEFECTO"      # default razonable; kit.conf puede pisarlo

# Qué NO cubre la firma de ESTE proyecto, en prosa y opcional. Vacío por defecto: un proyecto
# que no lo declara no miente, pero el informe lo dice en vez de dejar creer que no hay
# límites. Lo escribe el proyecto porque el kit no puede saberlo.
LIMITES=""
# Una `reglas` heredada del entorno (`export -f`) taparía un `kit.conf` que no la llega a definir.
unset -f reglas
# shellcheck disable=SC1090
. "$CONF"
type verificaciones >/dev/null 2>&1 || {
    echo "❌ kit.conf no define la función verificaciones()" >&2; exit 3; }
if reglas_sin_cargar "$CONF"; then
    echo "❌ kit.conf declara reglas() pero, cargado, no la define: un error de sintaxis o un heredoc" >&2
    echo "   sin cerrar la dejan fuera. No se firma: las reglas no se habrían mirado." >&2
    exit 3
fi

# La foto se toma dos veces, antes y después de los pasos: si difieren, lo que hay al
# terminar no es lo que los pasos vieron, y firmarlo sería firmar un árbol que nadie probó.
ANTES="$(arbol_foto)" || ANTES=""

verificaciones
# Las reglas de texto del proyecto, si las declara: un paso más, con el motor del kit.
# `declare -F`, y no `type`: un ejecutable `reglas` en el PATH no es la función de `kit.conf`.
declare -F reglas >/dev/null && paso "reglas del proyecto" reglas_del_proyecto

DESPUES="$(arbol_foto)" || DESPUES=""
if [ -n "$ANTES" ] && [ -n "$DESPUES" ] && [ "$ANTES" != "$DESPUES" ]; then
    INFORME="${INFORME}❌ el árbol cambió mientras se verificaba: lo que hay ahora no es lo que vieron los pasos."$'\n'
    INFORME="${INFORME}$(cambios_entre_fotos "$ANTES" "$DESPUES" | sed 's/^/     /')"$'\n'
    INFORME="${INFORME}     Si lo cambia un paso, vuelve a verificar; si lo genera siempre, ignóralo en .gitignore."$'\n'
    FALLOS=$((FALLOS+1))
fi

# Lógica repetida: avisa, no bloquea. Un duplicado puede ser deliberado, y quien lo decide
# es quien mira el cambio, no un script.
#
# Solo se reportan los grupos que TOCA este cambio: los preexistentes se repetirían en cada
# verificación hasta que nadie los lea. Se cuentan en una línea y se listan con /kit-duplicados.
printf '▶ %s\n' "lógica repetida"
TOCADOS="$ESTADO/.tocados"
{ git diff --cached --name-only; git diff --name-only
  git ls-files --others --exclude-standard; } 2>/dev/null | sort -u > "$TOCADOS"
DUP="$(python3 "$(dirname "${BASH_SOURCE[0]}")/busca-duplicados.py" $FUENTES --tocados "$TOCADOS" 2>&1)"
rm -f "$TOCADOS"
case "$DUP" in
  # Sin nada que mirar no hay verde ni lista que revisar: el aviso va tal cual.
  *"no he mirado nada"*) INFORME="${INFORME}${DUP}"$'\n' ;;
  # Se copia el texto tal cual: la salida limpia ya trae, cuando toca, la línea de cuántos
  # grupos preexistentes quedaron fuera del reporte.
  *"sin lógica repetida"*) INFORME="${INFORME}${DUP}"$'\n' ;;
  *) INFORME="${INFORME}⚠️  lógica repetida (mírala, no bloquea):"$'\n'"${DUP}"$'\n' ;;
esac

if [ -n "$LIMITES" ]; then
    INFORME="${INFORME}"$'\n'"LO QUE ESTA FIRMA NO CUBRE, según este proyecto:"$'\n'
    INFORME="${INFORME}$(printf '%s\n' "$LIMITES" | sed 's/^/    /')"$'\n'
else
    INFORME="${INFORME}"$'\n'"ℹ️  este proyecto no declara los límites de su firma (LIMITES en kit.conf)."$'\n'
fi

# El índice a medias no impide firmar —verificar no es commitear, y quien tiene el índice
# así puede querer saber si su árbol está verde—, pero tiene que saberlo aquí y no en el
# `git commit`, con el mensaje de la puerta.
DIVERGENTE="$(indice_divergente)"
if [ -n "$DIVERGENTE" ]; then
    INFORME="${INFORME}"$'\n'"⚠️  ÍNDICE DIVERGENTE: estas rutas tienen stageado un contenido que NO es el que se"$'\n'
    INFORME="${INFORME}    ha verificado. La puerta bloqueará el commit hasta que stagees el árbol:"$'\n'
    INFORME="${INFORME}$(printf '%s\n' "$DIVERGENTE" | sed 's/^/      /')"$'\n'
fi

if [ -n "$SUCIO" ]; then
    INFORME="${INFORME}"$'\n'"⚠️  ÁRBOL SUCIO: estos ficheros tienen cambios SIN STAGEAR o están sin trackear. Lo que se ha"$'\n'
    INFORME="${INFORME}    verificado es el árbol entero; si commiteas solo el índice, commitearás MENOS"$'\n'
    INFORME="${INFORME}    de lo que se ha probado:"$'\n'
    INFORME="${INFORME}$(printf '%s\n' "$SUCIO" | sed 's/^/      /')"$'\n'
fi

# ── La puerta de commit ──────────────────────────────────────────────────────────────────────
# Un hook `pre-commit` de git, regenerado en cada firma —también en rojo: la puerta tiene que
# existir para bloquear ese árbol—. Lleva copiada la definición de `huella_diff` con
# `declare -f`, así que la huella sigue teniendo una sola definición, en `lib-kit.sh`.
#
# Va siempre a `.agent-kit/pre-commit`. Si el repositorio no tiene `pre-commit`, o el que tiene
# es del kit (lleva la marca), se copia a los hooks de git. Si hay uno ajeno, o `core.hooksPath`
# está configurado, no se toca nada y el informe dice qué fichero es y qué línea añadir.
#
# El hook se ABRE si el repositorio ya no tiene `kit.conf`: sin él no hay quien firme, y un
# hook que sobrevive a desinstalar el kit no puede convertirse en un muro.
#
# LÍMITES DECLARADOS: no frena `--no-verify`, un git que no lea los hooks del repositorio, ni
# los commits que git crea sin pasar por `pre-commit` (merge, revert, cherry-pick, rebase).
instala_puerta() {
    local propio="$ESTADO/pre-commit" hooks destino
    {
        echo '#!/usr/bin/env bash'
        echo "# $MARCA_PUERTA. La regenera verifica.sh en cada firma; no la edites."
        echo '# Exige que la firma de .agent-kit/verificacion.txt sea del árbol que se va a commitear,'
        echo '# salvo openspec/, de una verificación verde, y que el índice no lleve contenido distinto'
        echo '# de ese árbol. Si el repositorio ya no tiene kit.conf, deja pasar: ya no usa el kit. No'
        echo '# frena --no-verify, un git que no lea los hooks del repositorio, ni los commits de'
        echo '# merge, revert, cherry-pick o rebase.'
        echo 'set -u'
        echo 'RAIZ="$(git rev-parse --show-toplevel)" || exit 1'
        echo 'cd "$RAIZ" || exit 1'
        echo '[ -f kit.conf ] || exit 0'
        # TODAS las que usa la foto, no solo la de arriba: si falta una, dentro del hook queda
        # indefinida, la foto falla y la puerta bloquea cualquier commit. Lo cazó el banco.
        declare -f cache_foto
        declare -f fallo_sin_huella
        declare -f arbol_foto
        declare -f huella_diff
        declare -f firma_dice
        declare -f indice_divergente
        cat <<'HOOK'
M=".agent-kit/verificacion.txt"
HUELLA="$(huella_diff)" || {
    echo "❌ ios-agent-kit: no se pudo fotografiar el árbol, así que no hay firma que valga." >&2
    echo "   Mira si hay ficheros sin permiso de lectura o un filtro de .gitattributes sin instalar." >&2
    exit 1
}
DIV="$(indice_divergente)"
if [ -n "$DIV" ]; then
    { echo "❌ ios-agent-kit: el índice lleva contenido que NO es el árbol verificado:"
      printf '%s\n' "$DIV" | sed 's/^/     /'
      echo "   Se commitea el índice, no el árbol. Stagea el árbol o vuelve a verificar."; } >&2
    exit 1
fi
[ -f "$M" ] && firma_dice "$M" "diff: $HUELLA" && firma_dice "$M" "resultado: verde" && exit 0
cat >&2 <<'MSG'
❌ ios-agent-kit: no hay verificación firmada para lo que se va a commitear.
   Corre /kit-verifica y commitea después. Stagear lo que ya se verificó no invalida la firma;
   editar el árbol después de firmar, sí.
MSG
exit 1
HOOK
    } > "$propio"
    chmod +x "$propio"

    hooks="$(git rev-parse --git-path hooks)"
    destino="$hooks/pre-commit"
    if [ -n "$(git config --get core.hooksPath)" ]; then
        INFORME="${INFORME}"$'\n'"ℹ️  PUERTA DE COMMIT: este repositorio usa core.hooksPath, así que no se toca. Añade a $destino:"$'\n'"    bash .agent-kit/pre-commit"$'\n'
    elif [ -e "$destino" ] && ! grep -q "$MARCA_PUERTA" "$destino"; then
        INFORME="${INFORME}"$'\n'"ℹ️  PUERTA DE COMMIT: $destino ya existe y no es del kit, así que no se toca. Añádele:"$'\n'"    bash .agent-kit/pre-commit"$'\n'
    elif [ -e "$destino" ]; then
        cp "$propio" "$destino" && chmod +x "$destino" \
            || INFORME="${INFORME}"$'\n'"⚠️  PUERTA DE COMMIT: no se pudo refrescar $destino. El hook que hay se queda como estaba."$'\n'
    elif mkdir -p "$hooks" && cp "$propio" "$destino" && chmod +x "$destino"; then
        INFORME="${INFORME}"$'\n'"ℹ️  puerta de commit instalada en $destino"$'\n'
    else
        INFORME="${INFORME}"$'\n'"⚠️  PUERTA DE COMMIT: no se pudo escribir $destino. Este repositorio queda SIN puerta."$'\n'
    fi
}
instala_puerta

# UNA sola llamada, y su resultado se escribe en la firma: el digest y `/kit-estado` leen esa
# línea en vez de volver a detectar (cuesta 0,3 s, inaceptable en un hook de cada turno).
TOOLCHAIN="$(toolchain)"

# La foto, ANTES de escribir nada: si el árbol no se puede fotografiar no hay firma posible, y
# escribir uno de todos modos sería peor que no escribir ninguno —el valor se guardaría y
# después cuadraría consigo mismo—. Sale con 3, que es «no pude mirar», no «está mal».
HUELLA="$(huella_diff)" || {
    printf '%s\n' "$INFORME" >&2
    cat >&2 <<'NOFOTO'

❌ no se pudo fotografiar el árbol de trabajo, así que NO se firma nada.
   Suele ser un fichero sin permiso de lectura para tu usuario, o un filtro declarado en
   .gitattributes que no está instalado (Git LFS, por ejemplo). Arréglalo y vuelve a verificar.
   El caché de la foto (~/.cache/ios-agent-kit/foto) ya se ha tirado por si era él: es
   desechable, y la siguiente verificación lo reconstruye.
NOFOTO
    exit 3
}

{
    echo "verificado: $(date -u +%FT%TZ)"
    echo "diff: $HUELLA"
    echo "rama: $(git rev-parse --abbrev-ref HEAD)"
    # Lo que hace que «verificado» no se lea como «esto pasa» sino como «esto pasó aquí».
    echo "toolchain: $TOOLCHAIN"
    [ -n "$LIMITES" ] && echo "limites: declarados" || echo "limites: sin declarar"
    # Lo lee `--comprueba`: sin esta línea, un marker de una corrida en rojo sería
    # indistinguible de uno verde.
    [ "$FALLOS" -eq 0 ] && echo "resultado: verde" || echo "resultado: rojo ($FALLOS paso(s))"
    echo
    printf '%s' "$INFORME"
} > "$MARKER"

printf '%s' "$INFORME"
[ -n "$SUCIO" ] && echo "⚠️  hay cambios sin stagear o ficheros sin trackear: se ha verificado el árbol entero, y un commit del índice lleva menos."
# El alcance va EN la línea del veredicto, no debajo: una línea aparte se lee como un aviso
# más y se salta.
[ "$FALLOS" -eq 0 ] && echo "✅ verde · toolchain: $TOOLCHAIN · firmado contra el árbol verificado — no dice nada de otros toolchains." \
                    || echo "❌ $FALLOS paso(s) en rojo · toolchain: $TOOLCHAIN — sin firma útil."

# 0 verde · 1 rojo · 3 «no pude mirar». El rojo es 1 SIEMPRE, no el número de pasos: con el
# recuento, exactamente tres pasos en rojo serían indistinguibles de «no hay kit.conf». El
# recuento vive en el informe y en la línea `resultado:` de la firma.
[ "$FALLOS" -eq 0 ] && exit 0 || exit 1
