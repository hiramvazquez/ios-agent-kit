#!/usr/bin/env bash
# El informe de cada agente del kit lo guarda Claude Code al terminar el agente, no quien orquesta.
#
# Uso:  informes.sh --recoge   los hooks `PostToolUse` sobre `SubagentHandback` y `SubagentStop`:
#                              leen el JSON de Claude Code y guardan el informe en `.agent-kit/`
#       informes.sh --guarda   el hook `PreToolUse`: sale con 2, con el motivo por stderr, si la
#                              llamada escribe o nombra uno de esos informes
#
# `--recoge` escribe `revisor.txt`, `aceptacion.txt`, `visual.txt` o `auditor.txt`, según el agente,
# en `.agent-kit/` de la raíz git del `cwd` del hook, que es el directorio de la sesión. En modo
# automático el agente entrega su informe con `SubagentHandback`, y su último mensaje no es el
# informe. Por eso la entrega se aparta en `.entrega-<agent_id>`, y `SubagentStop` usa la apartada
# o, si no la hay, `last_assistant_message`. Cabecera (agente, agent_id, hora, vía y sha256 del
# informe), una línea en blanco y el informe tal cual. Una pasada sin informe borra el fichero.
# Lo leen `rodaja.sh --revisada` y `--juzgada`. Nunca bloquea: sale siempre con 0.
#
# `--guarda` rechaza un `Edit`, `Write`, `MultiEdit` o `NotebookEdit` cuya ruta sea uno de esos
# informes o una entrega apartada dentro de un `.agent-kit/`, y un `Bash` que los nombre. Lo demás
# pasa sin decir nada.
#
# LÍMITES DECLARADOS:
#   - El nombre del plugin va fijo: un plugin renombrado no guarda informes.
#   - Fuera de un repositorio git no escribe nada. Y escribe en el de la sesión: una sesión abierta
#     en otro repositorio no deja el informe donde lo busca `rodaja.sh`.
#   - Un fichero por agente: dos pasadas a la vez se pisan, y queda la última en terminar. El
#     informe no dice de qué cambio es. Con el plugin cargado dos veces, el segundo `SubagentStop`
#     de la misma pasada ya no encuentra la entrega y borra el informe: la ronda no se marca.
#   - El sha256 dice si el cuerpo se tocó sin rehacer la cabecera; no quién escribió el fichero.
#   - `--guarda` solo ve el texto de cada llamada: una ruta compuesta por trozos, un script escrito
#     antes y ejecutado después, una ruta escrita de otra forma (`.agent-kit/./revisor.txt`, otras
#     mayúsculas) o las herramientas de un MCP se le escapan. Rechaza también leerlos desde `Bash`,
#     aunque solo lea: se leen con `Read`.
#   - Ante la duda, `--guarda` deja pasar: sin JSON, sin python o con un JSON roto. Y `--recoge`
#     nunca para al agente, y su error solo se ve con `claude --debug`. Si falla sabiendo ya de qué
#     agente es, no queda informe, ni el anterior; si falla antes, queda el anterior, y si ya lo
#     citó una ronda, `rodaja.sh` no lo vuelve a usar.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

lee_entrada_hook

case "${1:-}" in
--guarda)
    # Antes de cada `Edit`, `Write` y `Bash`: sin `agent-kit` en la entrada, no arranca python.
    case "$ENTRADA" in *agent-kit*) ;; *) exit 0 ;; esac
    MOTIVO="$(printf '%s' "$ENTRADA" | python3 -I -S -c '
import json, re, sys
NOMBRE = r"(?:revisor|aceptacion|visual|auditor)\.txt|\.entrega-[^/\s]*"
RUTA = re.compile(r"(?:^|/)\.agent-kit/+(?:" + NOMBRE + r")$")
EN_BASH = re.compile(r"\.agent-kit/+(?:" + NOMBRE + r")")
try:
    d = json.loads(sys.stdin.read() or "")
    h, e = d.get("tool_name"), d.get("tool_input") or {}
    if h == "Bash":
        malo = bool(EN_BASH.search(str(e.get("command") or "")))
    elif h in ("Edit", "Write", "MultiEdit", "NotebookEdit"):
        f = e.get("notebook_path" if h == "NotebookEdit" else "file_path")
        malo = isinstance(f, str) and bool(RUTA.search(f))
    else:
        malo = False
    if malo:
        print("❌ El informe de un agente del kit lo guarda un hook al terminar el agente, y `rodaja.sh`"
              " lo lee de ahí: no lo escribas ni lo copies tú. Marca la ronda del revisor con"
              " `rodaja.sh --revisada <cambio> <VEREDICTO>` y la del juez con"
              " `rodaja.sh --juzgada <cambio> sí|no|pedido`. Si necesitas leerlo, usa Read.", end="")
except Exception:
    pass
' 2>/dev/null)" || exit 0
    [ -n "$MOTIVO" ] || exit 0
    printf '%s\n' "$MOTIVO" >&2
    exit 2 ;;
--recoge)
    [ -n "$ENTRADA" ] || exit 0
    printf '%s' "$ENTRADA" | python3 -I -S -c '
import datetime, hashlib, json, os, re, subprocess, sys
AGENTES = {"ios-agent-kit:reviewer": "revisor", "ios-agent-kit:aceptacion": "aceptacion",
           "ios-agent-kit:visual": "visual", "ios-agent-kit:auditor": "auditor"}

def escribe(ruta, texto):
    # Temporal y renombrado en el mismo directorio: quien lee no ve nunca un fichero a medias.
    tmp = "%s.tmp.%d" % (ruta, os.getpid())
    with open(tmp, "w", encoding="utf-8", newline="") as fh:
        fh.write(texto)
    os.replace(tmp, ruta)

def borra(ruta):
    try:
        os.remove(ruta)
    except OSError:
        pass

d = json.loads(sys.stdin.read() or "")
tipo, aid = d.get("agent_type"), d.get("agent_id")
if tipo not in AGENTES or not isinstance(aid, str) or not re.fullmatch(r"[A-Za-z0-9_-]+", aid):
    sys.exit(0)
r = subprocess.run(["git", "-C", d.get("cwd") or ".", "rev-parse", "--show-toplevel"],
                   capture_output=True, text=True)
if r.returncode != 0 or not r.stdout.strip():
    sys.exit(0)
dir_ = os.path.join(r.stdout.strip(), ".agent-kit")
entrega = os.path.join(dir_, ".entrega-" + aid)
evento = d.get("hook_event_name")
if evento == "PostToolUse":
    msg = (d.get("tool_input") or {}).get("message")
    if d.get("tool_name") == "SubagentHandback" and isinstance(msg, str) and msg.strip():
        os.makedirs(dir_, exist_ok=True)
        escribe(entrega, msg)
elif evento == "SubagentStop":
    # El de la pasada anterior se borra antes de nada: si esta falla a medias, no queda uno viejo
    # con el que marcar. Y la entrega apartada no sobrevive a su pasada.
    final = os.path.join(dir_, AGENTES[tipo] + ".txt")
    borra(final)
    try:
        if os.path.isfile(entrega):
            with open(entrega, encoding="utf-8", newline="") as fh:
                msg, via = fh.read(), "SubagentHandback"
        else:
            msg, via = d.get("last_assistant_message"), "SubagentStop"
        if isinstance(msg, str) and msg.strip():
            os.makedirs(dir_, exist_ok=True)
            hora = datetime.datetime.now().astimezone().isoformat(timespec="seconds")
            sha = hashlib.sha256(msg.encode("utf-8")).hexdigest()
            escribe(final, "agente: %s\nagent_id: %s\nhora: %s\nvia: %s\nsha256: %s\n\n%s"
                    % (tipo, aid, hora, via, sha, msg))
    finally:
        borra(entrega)
'
    # Su error queda en la salida de error, que `claude --debug` enseña; y sale con 0, porque un
    # hook que guarda no debe parar al agente.
    exit 0 ;;
*)
    echo "❌ uso: informes.sh --recoge | --guarda (los llama Claude Code, desde hooks/hooks.json)" >&2
    exit 1 ;;
esac
