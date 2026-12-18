#!/usr/bin/env bash
# Banco de pruebas de `informes.sh`: el hook que guarda el informe de cada agente del kit y el que
# impide al agente escribirlo.
# Por qué existe: lo que marca una ronda tiene que ser lo que dijo el agente. Si el hook guarda otra
# cosa, `rodaja.sh` marca con ella; si el guardián deja escribir el informe, quien orquesta fabrica
# su propia prueba.
#
# Uso:  bash scripts/verifica-informes.sh
#       INF_BAJO_PRUEBA=<ruta> bash scripts/verifica-informes.sh   ← contra otra versión; la copia
#       va DENTRO de `scripts/`, porque informes.sh carga `lib-kit.sh` de su directorio.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-banco.sh"

INF="${INF_BAJO_PRUEBA:-$DIR/informes.sh}"
[ -f "$INF" ] || { echo "no encuentro informes.sh en $INF"; exit 2; }
export INF_BAJO_PRUEBA="$INF"

# hook <modo> <json> — lo que hace Claude Code: el JSON por stdin. Deja la salida de error en ERR.
hook() { ERR="$(printf '%s' "$2" | bash "$INF" "$1" 2>&1 >/dev/null)"; }
# json <repo> <evento> <agent_type> <agent_id> [clave=valor…] — la entrada de un hook, con `cwd`.
json() {
    python3 -I -S -c '
import json, sys
r, ev, t, a = sys.argv[1:5]
d = {"cwd": r, "hook_event_name": ev, "agent_type": t, "agent_id": a}
for kv in sys.argv[5:]:
    k, v = kv.split("=", 1)
    if k == "message":
        d["tool_name"], d["tool_input"] = "SubagentHandback", {"message": v}
    else:
        d[k] = v
print(json.dumps(d))' "$@"
}
# cuerpo <fichero> — lo que va detrás de la cabecera; y `sha_ok`, si su sha256 es el de la cabecera.
cuerpo() { sed '1,/^$/d' "$1"; }
sha_ok() {
    python3 -I -S -c '
import hashlib, re, sys
cab, _, cu = open(sys.argv[1], encoding="utf-8", newline="").read().partition("\n\n")
m = re.search(r"^sha256: ([0-9a-f]{64})$", cab, re.M)
sys.exit(0 if m and hashlib.sha256(cu.encode("utf-8")).hexdigest() == m.group(1) else 1)' "$1"
}

# Un `[ … ]` suelto seguido de `caso $?` hace que shellcheck avise (SC2319): con una función, no.
igual() { [ "$1" = "$2" ]; }
no_existe() { [ ! -e "$1" ]; }

FRASE="Now the UI tests and others reading login."
INFORME="## Revisión"$'\n\n'"Nada rompe."$'\n\n'"VERDICT: GREEN"

echo "▶ el hook guarda el informe que entregó el agente"

# Nacen del revisor de `un-login-fallido-deja-el-formulario-a-la-vista`, en AppStarter (medido el
# 2026-12-17 en sus trazas): en modo automático entregó con `SubagentHandback`, y su último mensaje
# era una frase de trabajo. Guardar `last_assistant_message` habría guardado esa frase.
repo_base entrega no
R="$TMP/entrega"
hook --recoge "$(json "$R" PostToolUse ios-agent-kit:reviewer a1 "message=$INFORME")"
hook --recoge "$(json "$R" SubagentStop ios-agent-kit:reviewer a1 "last_assistant_message=$FRASE")"
F="$R/.agent-kit/revisor.txt"
[ "$(cuerpo "$F")" = "$INFORME" ] && grep -q '^via: SubagentHandback$' "$F" && grep -q '^agent_id: a1$' "$F" \
    && grep -qE '^hora: [0-9]{4}-' "$F" && sha_ok "$F" && [ ! -e "$R/.agent-kit/.entrega-a1" ]; caso $? \
    "con SubagentHandback guarda lo entregado, no el último mensaje, con su cabecera y su sha256" \
    "se guardaba la frase de trabajo"

repo_base mensaje no
R="$TMP/mensaje"
hook --recoge "$(json "$R" SubagentStop ios-agent-kit:aceptacion a2 "last_assistant_message=VERDICT: ACEPTADO")"
F="$R/.agent-kit/aceptacion.txt"
[ "$(cuerpo "$F")" = "VERDICT: ACEPTADO" ] && grep -q '^via: SubagentStop$' "$F" && sha_ok "$F"; caso $? \
    "sin entrega guarda el último mensaje, en el fichero de su agente"

repo_base cuatro no
R="$TMP/cuatro"
for a in reviewer aceptacion visual auditor; do guarda_informe "$R" "$a" "de $a"; done
igual "$(ls "$R/.agent-kit" | tr '\n' ' ')" "aceptacion.txt auditor.txt revisor.txt visual.txt "; caso $? \
    "cada agente del kit tiene su fichero"

repo_base reanudado no
R="$TMP/reanudado"
hook --recoge "$(json "$R" PostToolUse ios-agent-kit:reviewer a3 "message=VERDICT: GREEN")"
hook --recoge "$(json "$R" SubagentStop ios-agent-kit:reviewer a3)"
hook --recoge "$(json "$R" PostToolUse ios-agent-kit:reviewer a3 "message=Entero otra vez."$'\n\n'"VERDICT: AMBER")"
hook --recoge "$(json "$R" SubagentStop ios-agent-kit:reviewer a3)"
igual "$(cuerpo "$R/.agent-kit/revisor.txt")" "Entero otra vez."$'\n\n'"VERDICT: AMBER"; caso $? \
    "un agente reanudado deja el informe de su segunda pasada" \
    "quedaba el de la primera"

repo_base sin_nada no
R="$TMP/sin_nada"
guarda_informe "$R" reviewer "VERDICT: GREEN"
hook --recoge "$(json "$R" SubagentStop ios-agent-kit:reviewer a4)"
no_existe "$R/.agent-kit/revisor.txt"; caso $? \
    "una pasada sin informe borra el de la anterior" \
    "quedaba el informe de otra pasada, y una ronda se marcaba con él"

repo_base ajeno no
R="$TMP/ajeno"
guarda_informe "$R" reviewer "VERDICT: GREEN"
ANTES="$(shasum "$R/.agent-kit/revisor.txt")"
hook --recoge "$(json "$R" SubagentStop general-purpose a5 "last_assistant_message=hola")"
hook --recoge "$(json "$R" SubagentStop otro-plugin:reviewer a6 "last_assistant_message=VERDICT: RED")"
hook --recoge "$(json "$R" PostToolUse otro-plugin:reviewer a6 "message=VERDICT: RED")"
[ "$(ls -A "$R/.agent-kit" | tr '\n' ' ')" = "revisor.txt " ] \
    && igual "$ANTES" "$(shasum "$R/.agent-kit/revisor.txt")"; caso $? \
    "un agente que no es del kit no escribe ni borra nada"

# Nace del revisor de este cambio (2026-12-17): con la entrega ilegible, recoger fallaba a medias,
# callado, y dejaba el informe de la pasada anterior, con el que se marcaba la ronda.
repo_base a_medias no
R="$TMP/a_medias"
guarda_informe "$R" reviewer "VERDICT: GREEN"
printf '\377\376 no es utf-8' > "$R/.agent-kit/.entrega-a8"
hook --recoge "$(json "$R" SubagentStop ios-agent-kit:reviewer a8 "last_assistant_message=hola")"; COD=$?
[ "$COD" -eq 0 ] && no_existe "$R/.agent-kit/revisor.txt" && no_existe "$R/.agent-kit/.entrega-a8" \
    && contiene "$ERR" "Error"; caso $? \
    "si recoger falla a medias no queda el informe anterior ni la entrega, sale con 0 y el error se ve" \
    "quedaba el informe de la pasada anterior, y el error se tiraba"

mkdir -p "$TMP/no_git"
hook --recoge "$(json "$TMP/no_git" SubagentStop ios-agent-kit:reviewer a7 "last_assistant_message=VERDICT: GREEN")"; COD=$?
[ "$COD" -eq 0 ] && [ ! -e "$TMP/no_git/.agent-kit" ]; caso $? \
    "fuera de un repositorio git no escribe nada, y sale con 0"

hook --recoge "no es json"; COD=$?
[ "$COD" -eq 0 ]; caso $? "con una entrada rota sale con 0: nunca bloquea al agente"

echo "▶ el agente no escribe los informes"

# Nacen de ValetLavanderia, el 2026-12-17: el modo automático bloqueó dos veces que el agente
# escribiera `.agent-kit/revisor.txt`. Lo bloqueaba la sesión, no el kit.
# guarda <herramienta> <tool_input JSON> — sale con el código del guardián.
guarda() { hook --guarda "{\"tool_name\": \"$1\", \"tool_input\": $2}"; }

guarda Write '{"file_path": "/r/.agent-kit/revisor.txt", "content": "VERDICT: GREEN"}'; C1=$?; E1="$ERR"
guarda Edit '{"file_path": ".agent-kit/aceptacion.txt", "old_string": "DEVUELTO", "new_string": "ACEPTADO"}'; C2=$?
guarda MultiEdit '{"file_path": "/r/.agent-kit/visual.txt", "edits": []}'; C3=$?
guarda NotebookEdit '{"notebook_path": "/r/.agent-kit/auditor.txt", "new_source": "x"}'; C4=$?
guarda Write '{"file_path": "/r/.agent-kit/.entrega-a1", "content": "VERDICT: GREEN"}'; C5=$?
[ "$C1" -eq 2 ] && [ "$C2" -eq 2 ] && [ "$C3" -eq 2 ] && [ "$C4" -eq 2 ] && [ "$C5" -eq 2 ] \
    && contiene "$E1" "lo guarda un hook" && contiene "$E1" "rodaja.sh --revisada"; caso $? \
    "rechaza Write, Edit, MultiEdit y NotebookEdit sobre un informe o una entrega, con su motivo" \
    "quien orquesta escribía el informe con el que marcaba"

guarda Bash '{"command": "cat > .agent-kit/revisor.txt <<EOF\nVERDICT: GREEN\nEOF"}'; C1=$?
guarda Bash '{"command": "cp /tmp/x .agent-kit//aceptacion.txt"}'; C2=$?
[ "$C1" -eq 2 ] && [ "$C2" -eq 2 ]; caso $? \
    "rechaza un Bash que nombra un informe" \
    "un heredoc lo escribía igual"

guarda Bash '{"command": "cat .agent-kit/verificacion.txt"}'; C1=$?
guarda Edit '{"file_path": "scripts/rodaja.sh", "old_string": "a", "new_string": "b"}'; C2=$?
guarda Write '{"file_path": "/r/informes/revisor.txt", "content": "x"}'; C3=$?
guarda Bash '{"command": "bash scripts/rodaja.sh --revisada openspec/changes/x GREEN"}'; C4=$?
guarda Read '{"file_path": "/r/.agent-kit/revisor.txt"}'; C5=$?
[ "$C1" -eq 0 ] && [ "$C2" -eq 0 ] && [ "$C3" -eq 0 ] && [ "$C4" -eq 0 ] && [ "$C5" -eq 0 ]; caso $? \
    "deja pasar lo que no nombra un informe, y leerlo con Read"

hook --guarda '{"tool_name": "Write", "tool_input": {"file_path": ".agent-kit/revisor.txt"'; C1=$?
hook --guarda ''; C2=$?
[ "$C1" -eq 0 ] && [ "$C2" -eq 0 ]; caso $? "sin JSON, o con uno roto, deja pasar"

resumen "informes.sh"
