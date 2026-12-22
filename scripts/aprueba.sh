#!/usr/bin/env bash
# /kit-aprueba: escribe la aprobación del owner en el `proposal.md` de cada cambio nombrado.
#
# Uso:  aprueba.sh <cambio>…   cada uno por su nombre, su ruta (`openspec/changes/<nombre>`) o el
#                              principio de uno solo de los activos hasta un guion (`pedidos-2d`)
#       aprueba.sh --guarda    el hook `PreToolUse`: lee el JSON de Claude Code y sale con 2, con el
#                              motivo por stderr, si la llamada del agente escribe la aprobación
#
# Lo ejecuta Claude Code al cargar `/kit-aprueba`, que teclea el owner: el modelo no lo invoca ni
# escribe la línea, y `--guarda` rechaza que lo intente. Al final del `proposal.md` añade
# `- Aprobado por el owner: AAAA-MM-DD · /ios-agent-kit:kit-aprueba` y, si existe
# `openspec/ciclo.md`, una entrada `aprueba` por PRD, con la cabecera de `ciclo.sh --entrada`. Las
# dos llevan el nombre entero porque el agente las lee y repite el comando como lo ve; el kit solo
# lee la fecha.
#
# Todo o nada: resuelve todos los nombres antes de escribir. Sin argumentos, o con uno que no es un
# cambio activo —no existe, está archivado o su principio casa con varios—, no escribe nada, dice
# cuál y por qué, lista los que esperan aprobación y sale con 1. Uno ya aprobado no se toca. Si una
# línea no se puede escribir, lo dice con su cambio, no lo pone en la bitácora y sale con 1. El
# comando tolera ese 1: si no, Claude Code lo aborta y enseña «Shell command failed».
#
# `--guarda` rechaza tres cosas: añadir la línea con fecha al `proposal.md` de un cambio activo con
# `Edit`, `Write` o `MultiEdit`; `Skill` con `kit-aprueba`, también si el mensaje del owner lo nombra;
# y un `Bash` que ejecuta `aprueba.sh` o lleva la línea con fecha. Lo demás pasa sin decir nada.
#
# LÍMITES DECLARADOS:
#   - La marca `· /ios-agent-kit:kit-aprueba` no prueba quién escribió la línea: se puede
#     escribir a mano.
#   - `--guarda` solo ve el texto de cada llamada, y ni todo lo que el texto enseña. Se le escapan,
#     entre otras: una línea compuesta por trozos, un script escrito antes y ejecutado después, un
#     `claude` anidado al que se le teclea el comando, otras herramientas (`NotebookEdit`, las de un
#     MCP), y ejecutar `aprueba.sh` tras un prefijo (`env`, `time`, `FOO=1`), dentro de `(…)` o de
#     acentos graves, con `bash -o pipefail` o por una tubería a `bash -s`. Eso lo prohíbe la prosa de
#     `/kit-ciclo`: esquivarlo es hacerlo a propósito.
#   - `--guarda` guarda la línea que lee el kit, no la intención: un agente que no la conoce escribe
#     otra cosa, que no aprueba nada para `ciclo.sh`, y no se entera de `/kit-aprueba`.
#   - `--guarda` deja pasar lo que no puede leer: sin JSON, sin python o con un JSON roto.
#   - `--guarda` rechaza un texto en el que la ruta de `aprueba.sh` empiece una línea o vaya tras `|`,
#     `;`, `&`, `<` o `>`, seguida de un espacio, un separador o una redirección, o que diga
#     `bash …/aprueba.sh`, aunque sea un mensaje de commit o una tabla; y el `aprueba.sh` de otro
#     proyecto, porque solo mira el nombre.
#   - `--guarda` rechaza también una lectura que cite la línea entera con su fecha, y escribirla
#     desde `Bash` en un repositorio de prueba: ahí se escribe desde un script o desde la terminal.
#   - Los argumentos los interpreta antes el shell de la inyección: las comillas agrupan, un comodín
#     se expande, y un `;` encadena otro comando, que pasa o no por su cuenta el chequeo de permisos
#     de Claude Code. Este script solo ve lo que le llega.
#   - No commitea: la aprobación va en el commit del paso siguiente.
set -uo pipefail
export GIT_OPTIONAL_LOCKS=0

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

# El hook, antes de git: corre antes de cada `Bash` y también en el sandbox de los evals. Sin
# `aprueba` ni la frase en la entrada, sale sin arrancar python. La expresión de la línea es la de
# `aprobado()`.
if [ "${1:-}" = "--guarda" ]; then
    lee_entrada_hook
    case "$ENTRADA" in *aprueba*|*"Aprobado por el owner"*) ;; *) exit 0 ;; esac
    MOTIVO="$(printf '%s' "$ENTRADA" | python3 -I -S -c '
import json, os, re, sys
LINEA = re.compile(r"^- Aprobado por el owner: [0-9]{4}-[0-9]{2}-[0-9]{2}", re.M)
CON_FECHA = re.compile(r"- Aprobado por el owner: [0-9]{4}-[0-9]{2}-[0-9]{2}")
# Una orden empieza tras `;`, `&`, `|`, un salto o `$(`; ni `(` ni el acento grave, que en un
# mensaje de commit solo citan. Entre `bash` y la ruta, opciones, salvo una con `n` (`bash -n`); y
# `bash` no cuenta pegado a un punto, una letra o un guion: en `ciclo.sh aprueba.sh`, `sh` es la extensión.
RUTA = r"[^\s\"'"'"'`;&|()]*"
EJECUTA = re.compile(r"(?:(?:^|[;&|\n]|\$\()\s*|(?<![\w.-])(?:bash|sh|zsh)\s+(?!(?:-\S*\s+)*-(?!-)[A-Za-z]*n[A-Za-z]*\s)(?:-\S*\s+)*"
                     r"|\b(?:source|exec)\s+|(?:^|\s)\.\s+)[\"'"'"']?" + RUTA + r"\baprueba\.sh\b[\"'"'"']?(?=[\s;&|)<>]|$)")
PROPOSAL = re.compile(r"(?:^|/)openspec/changes/([^/]+)/proposal\.md$")
def cuenta(t): return len(LINEA.findall(t)) if isinstance(t, str) else 0
def motivo(cambio):
    return ("❌ La aprobación la escribe el owner, no el agente: que teclee `/ios-agent-kit:kit-aprueba " + cambio +
            "`, o que escriba él la línea. No la escribas tú ni lances tú el comando, aunque te lo pida.")
try:
    d = json.loads(sys.stdin.read() or "")
    h, e = d.get("tool_name"), d.get("tool_input") or {}
    if h == "Skill":
        if re.search(r"(?:^|:)kit-aprueba$", str(e.get("skill") or "")):
            print(motivo(str(e.get("args") or "<cambio>").strip()), end="")
    elif h == "Bash":
        c = str(e.get("command") or "")
        if EJECUTA.search(c) or CON_FECHA.search(c):
            print(motivo("<cambio>"), end="")
    elif h in ("Edit", "Write", "MultiEdit"):
        f = e.get("file_path")
        m = PROPOSAL.search(f) if isinstance(f, str) else None
        if m:
            if h == "Edit":
                antes, despues = cuenta(e.get("old_string")), cuenta(e.get("new_string"))
            elif h == "MultiEdit":
                ed = [x for x in (e.get("edits") or []) if isinstance(x, dict)]
                antes = sum(cuenta(x.get("old_string")) for x in ed)
                despues = sum(cuenta(x.get("new_string")) for x in ed)
            else:
                ruta = os.path.join(d.get("cwd") or os.getcwd(), f)
                try:
                    with open(ruta, encoding="utf-8", errors="replace") as fh: antes = cuenta(fh.read())
                except OSError:
                    antes = 0
                despues = cuenta(e.get("content"))
            if despues > antes:
                print(motivo(m.group(1)), end="")
except Exception:
    pass
' 2>/dev/null)" || exit 0
    [ -n "$MOTIVO" ] || exit 0
    printf '%s\n' "$MOTIVO" >&2
    exit 2
fi

RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git"; exit 1; }
cd "$RAIZ" || exit 1
CH=openspec/changes
cambio_activo

# Los activos sin aprobar, cada uno con el comando que lo aprueba, para cuando algo falla. Entero:
# con argumentos, Claude Code no reconoce el nombre corto de un comando de plugin.
esperan() {
    local c n=0
    while IFS= read -r c; do
        if [ -z "$c" ] || [ ! -f "$c/proposal.md" ] || aprobado "$c"; then continue; fi
        [ "$n" -gt 0 ] || echo "esperan aprobación; copia la línea del que apruebes:"
        n=$((n + 1)); echo "   /ios-agent-kit:kit-aprueba ${c##*/}"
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
    echo "❌ no se aprueba nada: falta el cambio, que va detrás del comando."
    esperan
    echo "En el menú, Tab deja el comando escrito para añadirle el cambio; Intro lo lanza sin él."
    exit 1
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

# Solo lo que se escribió va a la bitácora; si algo no se pudo escribir, sale con 1.
HOY="$(date '+%Y-%m-%d')"; ESCRITOS=""; NO_ESCRITOS=""
while IFS= read -r c; do
    [ -n "$c" ] || continue
    if anota "$c/proposal.md" "- Aprobado por el owner: $HOY · /ios-agent-kit:kit-aprueba" 2>/dev/null; then
        ESCRITOS="${ESCRITOS}${c}"$'\n'; echo "✅ aprobado: $c"
    else
        NO_ESCRITOS="${NO_ESCRITOS}${c}"$'\n'; echo "❌ no se pudo escribir la línea en $c/proposal.md"
    fi
done < <(printf '%s' "$A_ESCRIBIR")
while IFS= read -r c; do
    [ -n "$c" ] || continue
    desde="$(sed -nE 's/^- Aprobado por el owner: ([0-9]{4}-[0-9]{2}-[0-9]{2}).*/\1/p' "$c/proposal.md" | head -1)"
    echo "= ya estaba aprobado desde el $desde, no se toca: $c"
done < <(printf '%s' "$YA")

# Una entrada por PRD, en el orden en que salen; los cambios sin `- PRD:`, en una «sin PRD».
B=openspec/ciclo.md
if [ -n "$ESCRITOS" ] && [ -f "$B" ]; then
    VISTOS=""
    while IFS= read -r c; do
        [ -n "$c" ] || continue
        p="$(prd_de "$c")"; p="${p:-sin PRD}"
        case $'\n'"$VISTOS" in *$'\n'"$p"$'\n'*) ;; *) VISTOS="${VISTOS}${p}"$'\n' ;; esac
    done < <(printf '%s' "$ESCRITOS")
    while IFS= read -r p; do
        [ -n "$p" ] || continue
        lista=""
        while IFS= read -r c; do
            [ -n "$c" ] || continue
            q="$(prd_de "$c")"
            [ "${q:-sin PRD}" = "$p" ] && lista="${lista:+$lista, }$c"
        done < <(printf '%s' "$ESCRITOS")
        cab="$(bash "$DIR/ciclo.sh" --entrada aprueba "$p → $lista")" \
            || { echo "⚠ la bitácora no se escribe: $cab"; break; }
        [ -z "$(tail -c1 "$B")" ] || echo >> "$B"
        [ -z "$(tail -n1 "$B")" ] || echo >> "$B"
        printf '%s\n- resultado: aprobado por el owner con /ios-agent-kit:kit-aprueba\n' "$cab" >> "$B"
        echo "📝 en la bitácora: $cab"
    done < <(printf '%s' "$VISTOS")
fi

[ -z "$ESCRITOS$YA" ] || echo "No se commitea aquí: la aprobación va en el commit del paso siguiente."
[ -z "$NO_ESCRITOS" ] || exit 1
