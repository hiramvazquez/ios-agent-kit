#!/usr/bin/env bash
# Las reglas de texto de `kit.conf`, solas: sin compilar ni firmar nada.
#
# Las mismas que `/kit-verifica` corre como el paso «reglas del proyecto», con el mismo motor
# (`regla*` en `lib-kit.sh`, `reglas.py`). Sirven para mirar antes de leer el código —lo hace el
# auditor—, para probar una regla nueva sin esperar al build y, sobre un solo fichero, para avisar
# al agente en cuanto lo escribe. Enseña todos los hallazgos: en el informe de la verificación, un
# paso en rojo solo guarda sus últimas líneas.
#
# Uso:  reglas.sh                    todo el repositorio del directorio actual
#       reglas.sh --fichero <ruta>   ese fichero y ningún otro, con el kit.conf de SU repositorio
#       reglas.sh --al-escribir      lo mismo, para el hook PostToolUse de `hooks/hooks.json`, y
#                                    solo con un fichero del proyecto de la sesión
#       reglas.sh --normas           las normas escritas del proyecto, las de las secciones que
#                                    declara `NORMAS` en `kit.conf`, con su número
#
# Sin opción y con `--fichero`, sale con 0 sin hallazgos, 1 con alguno —o con una regla que no
# puede mirar—, y 3 si no hay nada que mirar: fuera de un repositorio git, sin `kit.conf`, sin
# `reglas()` en él, con una `reglas()` declarada que no llega a definirse al cargarlo, o, con
# `--fichero`, con una ruta que no existe. Con `--fichero`, una regla que no aplica a ese fichero
# —otro directorio, otro patrón, un test o, para `regla_tests`, uno que no lo es— no dice nada: no
# es «no pude mirar».
#
# `--normas` imprime una línea por norma, `<número> · <texto> · <fichero>:<línea>`, y sale con 0. Sale
# con 3 sin `kit.conf`, si no declara `NORMAS` o si no se pueden listar: una sección que no existe,
# una norma sin número o un número repetido, cada uno con su `fichero:línea`. Fuera de git busca
# `kit.conf` subiendo desde el directorio actual, solo en directorios del usuario que no pueden
# escribir ni su grupo ni los demás: en el sandbox de las evals git no arranca, y el revisor tiene que
# poder listar sus normas igual.
#
# `--al-escribir` lee el JSON que Claude Code da al hook, saca de él `tool_input.file_path` y hace
# lo de `--fichero` con esa ruta. Traduce para el hook: un hallazgo, una regla que no pudo mirar o
# unas reglas que no se pudieron cargar salen con 2 y el texto en la salida de error, que Claude
# Code enseña al agente; lo demás, con 0 y sin escribir nada.
#
# Con `--fichero`, el repositorio sale de la ruta del fichero. Con `--al-escribir`, además, tiene que
# ser el de `CLAUDE_PROJECT_DIR`, el proyecto de la sesión: un fichero de otro repositorio —otro
# proyecto, un clon dentro de este— no se mira ni hace cargar nada. Cargar el `kit.conf` de un
# repositorio ajeno ejecutaría su código solo por escribir en él. Sin `CLAUDE_PROJECT_DIR`, el hook
# no mira nada.
#
# LÍMITES DECLARADOS:
#   - Carga `kit.conf`, y cargarlo ejecuta código del repositorio, como en `verifica.sh`. Sus
#     `paso` no se ejecutan aquí. Con `--al-escribir`, eso ocurre en CADA escritura del proyecto de
#     la sesión. Sobre un fichero solo se carga si su texto declara `reglas()` al principio de una
#     línea: una `reglas()` que llegue de otro fichero cargado desde `kit.conf` no se ve.
#   - Lo que el agente escribe fuera del repositorio de la sesión —otro proyecto, un clon anidado,
#     un directorio añadido con `--add-dir`, un worktree enlazado del mismo repositorio— no pasa por
#     las reglas al escribir. Lo ve la verificación de ese repositorio o de ese worktree.
#   - `--al-escribir` avisa; no deshace lo escrito. Lo que obliga es la firma: `verifica.sh` no
#     firma con una regla rota.
#   - Lo escrito por `Bash`, por un generador o por un editor no pasa por el hook.
#   - No recuerda lo ya avisado ni sabe qué es nuevo: un hallazgo de antes se repite en cada
#     escritura de ese fichero.
#   - `--normas` también carga `kit.conf`. Fuera de git, el `kit.conf` es el primero que encuentra
#     subiendo, y lo nombra si no es el del directorio de trabajo: si el proyecto no tiene, puede ser el
#     de un directorio de encima. No busca en un directorio que no sea del usuario o que puedan
#     escribir su grupo o los demás, como `/tmp`, tampoco en el de trabajo: sale con 3. En un sistema
#     donde los directorios del usuario son de escritura de grupo (umask 002), sin git no lista nada.
#     Las ACL no se miran, solo los bits de permiso: un directorio que una ACL abre a otros pasa.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

MODO=todo
RUTA=""
RAIZ_SESION=""
case "${1:-}" in
    "") ;;
    --fichero)
        MODO=fichero; RUTA="${2:-}"
        [ -n "$RUTA" ] || { echo "❌ --fichero necesita una ruta."; exit 3; } ;;
    --al-escribir) MODO=hook ;;
    --normas) MODO=normas ;;
    *) echo "❌ uso: reglas.sh [--fichero <ruta> | --al-escribir | --normas]"; exit 3 ;;
esac

# propio — el directorio es del usuario y nadie más puede escribir en él: ni su grupo ni los demás,
# mirado a través de un enlace. Sin git, solo en uno así se busca `kit.conf`: subiendo sin frontera
# se llega a `/tmp`, y cargar su `kit.conf` lo ejecuta.
propio() { [ -O "$1" ] && [ -z "$(find -H "$1" -maxdepth 0 \( -perm -020 -o -perm -002 \) 2>/dev/null)" ]; }

if [ "$MODO" = normas ]; then
    RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || {
        RAIZ="$PWD"
        while propio "$RAIZ" && [ ! -f "$RAIZ/kit.conf" ] && [ "$RAIZ" != / ]; do RAIZ="$(dirname "$RAIZ")"; done
        propio "$RAIZ" || {
            echo "❌ sin git, no se busca kit.conf en $RAIZ, que no es tuyo o lo pueden escribir otros (subiendo desde $PWD): no hay normas que listar."
            exit 3
        }
        [ "$RAIZ" = "$PWD" ] || echo "(sin git: el kit.conf de $RAIZ/kit.conf)"
    }
    cd "$RAIZ" || exit 3
    [ -f kit.conf ] || { echo "❌ no hay kit.conf en $RAIZ: no hay normas que listar."; exit 3; }
    normas_del_proyecto
    case $? in
        0) exit 0 ;;
        4) echo "kit.conf no declara NORMAS: el proyecto no declara normas."; exit 3 ;;
        *) echo "❌ las normas que declara NORMAS en kit.conf no se pueden listar."; exit 3 ;;
    esac
fi

# mira — carga `kit.conf` y corre sus reglas: las de todo el repositorio o, con RUTA, las de ese
# fichero. Sale con 0, 1 o 3, como dice la cabecera, y con 4 cuando `kit.conf` declara `reglas()`
# y no la deja definida: `--al-escribir` calla un 3 y avisa de un 4. Fuera, el 4 es un 3.
#
# `RAIZ` y `CONF` quedan puestas antes de cargar `kit.conf`, como en `verifica.sh`: un `kit.conf`
# puede usarlas.
mira() {
    local dirf
    if [ -n "$RUTA" ]; then
        dirf="$(cd "$(dirname "$RUTA")" 2>/dev/null && pwd -P)" && [ -f "$RUTA" ] \
            || { echo "❌ no existe $RUTA: no hay nada que mirar."; return 3; }
        RAIZ="$(git -C "$dirf" rev-parse --show-toplevel 2>/dev/null)" \
            || { echo "❌ $RUTA no está en un repo git: no hay reglas que mirar."; return 3; }
        # Ruta relativa a la raíz, como la escribiría el recorrido entero. `pwd -P` y git dan las
        # dos rutas sin enlaces: en macOS, `/var` es `/private/var`.
        case "$dirf" in
            "$RAIZ") REL="${RUTA##*/}" ;;
            "$RAIZ"/*) REL="${dirf#"$RAIZ"/}/${RUTA##*/}" ;;
            *) echo "❌ $RUTA queda fuera de $RAIZ."; return 3 ;;
        esac
    else
        RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" \
            || { echo "❌ no es un repo git: no hay reglas que mirar."; return 3; }
        REL=""
    fi
    # El hook solo mira el proyecto de la sesión: de otro repositorio no se carga nada.
    if [ -n "${RAIZ_SESION:-}" ] && [ "$RAIZ" != "$RAIZ_SESION" ]; then
        echo "$RUTA no es del proyecto de la sesión ($RAIZ_SESION): no se mira."; return 3
    fi
    cd "$RAIZ" || return 3

    CONF="$RAIZ/kit.conf"
    [ -f "$CONF" ] || { echo "❌ falta kit.conf en la raíz de $RAIZ: no hay reglas que mirar."; return 3; }
    # Sobre un fichero, `kit.conf` no se carga si su texto no declara `reglas()`: cargarlo ejecuta
    # su código, y el hook corre en cada escritura. Sin `reglas()`, no tiene nada que hacer ahí.
    if [ -n "$REL" ] && ! declara_reglas "$CONF"; then
        echo "kit.conf no declara reglas(): no hay reglas que mirar."; return 3
    fi

    # Lo que define `kit.conf` además de las reglas, inerte: aquí solo se miran ellas.
    paso() { :; }
    # Las leen `kit.conf` y las reglas, no este script: shellcheck no ve ese uso.
    # shellcheck disable=SC2034
    FUENTES="$FUENTES_POR_DEFECTO"
    # shellcheck disable=SC2034
    LIMITES=""
    unset -f reglas
    # shellcheck disable=SC1090
    . "$CONF"

    if reglas_sin_cargar "$CONF"; then
        echo "❌ las reglas de $CONF no se pudieron cargar: declara reglas() pero, cargado, no la define. Un error de sintaxis o un heredoc sin cerrar la dejan fuera."
        return 4
    fi
    declare -F reglas >/dev/null || {
        echo "kit.conf no declara reglas(): no hay reglas que mirar."; return 3; }

    # La lee `lib-kit.sh`, que shellcheck no sigue.
    # shellcheck disable=SC2034
    REGLAS_SOLO="$REL"
    # Sin `if`: bash no dispara el `trap ERR` de `reglas_del_proyecto` dentro de una condición.
    reglas_del_proyecto
    if [ "$REGLAS_ROTAS" -eq 0 ]; then
        echo "✅ reglas del proyecto${REL:+ en $REL}: ninguna rota."
        return 0
    fi
    echo "❌ reglas del proyecto${REL:+ en $REL}: $REGLAS_ROTAS rota(s)."
    return 1
}

if [ "$MODO" != hook ]; then
    mira
    COD=$?
    [ "$COD" -eq 4 ] && COD=3
    exit "$COD"
fi

# --al-escribir. La ruta sale del JSON con el mismo python que ya necesita el motor; sin JSON o sin
# ruta, no hay nada que mirar. Una ruta relativa se lee desde el `cwd` de la sesión. El JSON va por
# stdin y no en una variable de entorno: un `Edit` de un fichero grande trae el fichero entero, y
# por encima de `ARG_MAX` python no llegaría a arrancar.
# El proyecto de la sesión, sin enlaces, como lo da git para el fichero. Sin él no se mira nada: un
# `git -C ""` miraría el directorio actual.
[ -n "${CLAUDE_PROJECT_DIR:-}" ] || exit 0
RAIZ_SESION="$(git -C "$CLAUDE_PROJECT_DIR" rev-parse --show-toplevel 2>/dev/null)" || exit 0
lee_entrada_hook
# `-I -S`: sin `PYTHON*` ni el `site` del venv del proyecto; el porqué, en `inyecta-contexto.sh`.
RUTA="$(printf '%s' "$ENTRADA" | python3 -I -S -c '
import json, os, sys
try:
    d = json.loads(sys.stdin.read() or "")
    p = (d.get("tool_input") or {}).get("file_path")
    if isinstance(p, str) and p and "\n" not in p:
        print(os.path.join(d.get("cwd") or os.getcwd(), p), end="")
except Exception:
    pass
' 2>/dev/null)"
[ -n "$RUTA" ] || exit 0

SALIDA="$(mira 2>&1)"
COD=$?
case "$COD" in
    1)
        {
            echo "Las reglas de kit.conf, sobre $RUTA:"
            printf '%s\n' "$SALIDA"
            echo "Si lo rompe lo que acabas de escribir, arréglalo ahora, antes de seguir."
            echo "Si ya estaba antes de este cambio, no lo arregles fuera de alcance: dilo en tu informe."
        } >&2
        exit 2 ;;
    4)
        printf '%s\n' "$SALIDA" >&2
        exit 2 ;;
    *) exit 0 ;;
esac
