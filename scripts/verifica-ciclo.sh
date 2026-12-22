#!/usr/bin/env bash
# Banco de pruebas de `ciclo.sh`: el paso siguiente de una serie de PRDs.
# Por qué existe: `/kit-ciclo` hace lo que diga la primera línea de `ciclo.sh`, sin nadie
# mirando. Si decide mal —aplica algo sin aprobar, salta un aparcado, empieza dos a la vez— el
# error llega al código antes que al owner.
#
# Uso:  bash scripts/verifica-ciclo.sh
#       CICLO_BAJO_PRUEBA=<ruta absoluta> bash scripts/verifica-ciclo.sh   ← contra otra versión;
#       la copia va DENTRO de `scripts/`, porque carga `lib-kit.sh` de su directorio.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-banco.sh"

CIC="${CICLO_BAJO_PRUEBA:-$DIR/ciclo.sh}"
[ -f "$CIC" ] || { echo "no encuentro ciclo.sh en $CIC"; exit 2; }
APR="$(dirname "$CIC")/aprueba.sh"

# --- montaje ------------------------------------------------------------------------------

# prd <repo> <nombre> [depende-de]
prd() {
    mkdir -p "$TMP/$1/docs/prd"
    printf '# %s\n\nUn PRD de prueba.\n' "$2" > "$TMP/$1/docs/prd/$2.md"
    [ -n "${3:-}" ] && printf 'Depende de: %s\n' "$3" >> "$TMP/$1/docs/prd/$2.md"
    return 0
}

# cambio <repo> <nombre> <prd> <aprobado:si|no> <tareas cerradas:0|1|todas> [motivo de aparcado]
cambio() {
    local d="$TMP/$1/openspec/changes/$2"
    mkdir -p "$d"
    printf '# P\n\n- PRD: docs/prd/%s.md\n' "$3" > "$d/proposal.md"
    [ "$4" = si ] && printf -- '- Aprobado por el owner: 2026-11-26\n' >> "$d/proposal.md"
    case "$5" in
        1) printf -- '- [x] 1.1 hecha\n- [ ] 1.2 pendiente\n' ;;
        todas) printf -- '- [x] 1.1 hecha\n' ;;
        *) printf -- '- [ ] 1.1 pendiente\n' ;;
    esac > "$d/tasks.md"
    [ -n "${6:-}" ] && printf -- '- Aparcado: %s\n' "$6" >> "$d/tasks.md"
    return 0
}

# owner <repo> <cambio> <marca:x|-> [resultado] — una prueba del owner al final de las tareas del
# cambio, con su resultado debajo si lo lleva
owner() {
    local f="$TMP/$1/openspec/changes/$2/tasks.md" m=" "
    [ "$3" = x ] && m=x
    printf -- '- [%s] 2.1 Owner, en iPhone: la lista se guarda al volver\n' "$m" >> "$f"
    [ -n "${4:-}" ] && printf -- '      - Resultado: %s\n' "$4" >> "$f"
    return 0
}

# bitacora <repo> <cabecera>… — un `openspec/ciclo.md` con una entrada por cabecera
bitacora() {
    local r="$1" h; shift
    mkdir -p "$TMP/$r/openspec"
    for h in "$@"; do printf '%s\n- resultado: propuesto\n\n' "$h"; done > "$TMP/$r/openspec/ciclo.md"
}

# auditado <repo> <prd> <altos> [visto:si] — las marcas de la auditoría en el PRD
auditado() {
    printf -- '- Auditado: 2026-11-30 · 3 hallazgos, %s altos\n' "$3" >> "$TMP/$1/docs/prd/$2.md"
    [ "${4:-}" = si ] && printf -- '- Auditoría vista por el owner: 2026-11-30\n' >> "$TMP/$1/docs/prd/$2.md"
    return 0
}

# archiva <repo> <cambio> — como en un proyecto: a `archive/` y commiteado, porque un archivado sin
# commitear es un paso cortado, y `ciclo.sh` da `revisa-árbol`.
archiva() {
    mkdir -p "$TMP/$1/openspec/changes/archive"
    mv "$TMP/$1/openspec/changes/$2" "$TMP/$1/openspec/changes/archive/2026-11-26-$2"
    git -C "$TMP/$1" add -- openspec/changes/archive && git -C "$TMP/$1" commit -qm "archiva $2"
}

# ronda <repo> <prd> <altos> <medias> <etiquetadas> [visto:si] — una ronda con la línea de hoy
ronda() {
    printf -- '- Auditado: 2026-12-09 · 3 hallazgos, %s altos, %s medias, %s etiquetadas\n' "$3" "$4" "$5" \
        >> "$TMP/$1/docs/prd/$2.md"
    [ "${6:-}" = si ] && printf -- '- Auditoría vista por el owner: 2026-12-09\n' >> "$TMP/$1/docs/prd/$2.md"
    return 0
}

# arreglo <repo> <nombre> <prd> <ronda> <aprobado:si|no> [archivado] — un cambio que corrige una ronda
arreglo() {
    local d="$TMP/$1/openspec/changes/$2"
    mkdir -p "$d"
    printf '# Arreglo\n\n- PRD: docs/prd/%s.md\n- Corrige: ronda %s · auditoría del 2026-12-09\n' "$3" "$4" \
        > "$d/proposal.md"
    [ "$5" = si ] && printf -- '- Aprobado por el owner: 2026-12-09\n' >> "$d/proposal.md"
    printf -- '- [ ] 1.1 pendiente\n' > "$d/tasks.md"
    [ "${6:-}" = archivado ] && archiva "$1" "$2"
    return 0
}

# resuelto_con_rondas <repo> <n> <altos> <medias> <etiquetadas> — PRD1 resuelto con n rondas
# iguales, cada una con su arreglo archivado salvo la última, y PRD2 sin cambio.
resuelto_con_rondas() {
    local i
    repo_base "$1" no; prd "$1" PRD1; prd "$1" PRD2
    cambio "$1" uno PRD1 si 1; archiva "$1" uno
    for ((i = 1; i <= $2; i++)); do
        ronda "$1" PRD1 "$3" "$4" "$5"
        [ "$i" -lt "$2" ] && arreglo "$1" "arreglo$i" PRD1 "$i" si archivado
    done
    return 0
}

# design_system <repo> <ruta>… — `DESIGN_SYSTEM` en `kit.conf`, y un `docs/DESIGN-SYSTEM.md` si es esa
# ruta; los dos commiteados, porque sin commitear ensuciarían el árbol.
design_system() {
    local r="$1"; shift
    printf 'DESIGN_SYSTEM="%s"\nverificaciones() { :; }\n' "$*" > "$TMP/$r/kit.conf"
    git -C "$TMP/$r" add kit.conf
    case " $* " in *" docs/DESIGN-SYSTEM.md "*)
        printf '# DS\n' > "$TMP/$r/docs/DESIGN-SYSTEM.md"; git -C "$TMP/$r" add docs/DESIGN-SYSTEM.md ;; esac
    git -C "$TMP/$r" commit -qm conf
}
# pantallas <repo> <prd> <pantallas> — su línea `Pantallas:`
pantallas() { printf 'Pantallas: %s\n' "$3" >> "$TMP/$1/docs/prd/$2.md"; }
# maqueta <repo> <prd> <pantalla> <estado> [valor] — una línea `- Maqueta:`; sin valor, con un PNG
# vacío en `docs/prd/maquetas/`, que no ensucia el árbol
maqueta() {
    local v="${5:-}"
    if [ -z "$v" ]; then
        v="docs/prd/maquetas/$3-${4// /-}.png"
        mkdir -p "$TMP/$1/docs/prd/maquetas"; : > "$TMP/$1/$v"
    fi
    printf -- '- Maqueta: %s · %s · %s\n' "$3" "$4" "$v" >> "$TMP/$1/docs/prd/$2.md"
}
# cinco <repo> <prd> <pantalla> — los cinco estados de la pantalla, cada uno con su PNG
cinco() { local e; for e in "con datos" vacío cargando error teclado; do maqueta "$1" "$2" "$3" "$e"; done; }

ciclo() { ( cd "$TMP/$1" && bash "$CIC" 2>&1 ); }
entrada() { ( cd "$TMP/$1" && shift && bash "$CIC" --entrada "$@" 2>&1 ); }
aprueba() { ( cd "$TMP/$1" && shift && bash "$APR" "$@" 2>&1 ); }
huella() { cat "$TMP/$1"/openspec/changes/*/proposal.md 2>/dev/null | shasum; }
primera() { printf '%s\n' "$1" | head -1; }
igual() { [ "$1" = "$2" ]; }

# --- los casos ----------------------------------------------------------------------------

echo "▶ el paso siguiente sale del disco"

repo_base sin_cambio no; prd sin_cambio PRD1; prd sin_cambio PRD2
S="$(ciclo sin_cambio)"
igual "$(primera "$S")" "propone docs/prd/PRD1.md"; caso $? \
    "un PRD sin cambio se propone, el primero"

repo_base natural no; prd natural PRD10; prd natural PRD2
S="$(ciclo natural)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "orden natural: PRD2 antes que PRD10"

repo_base ya_propuesto no; prd ya_propuesto PRD1; prd ya_propuesto PRD2
cambio ya_propuesto uno PRD1 no 0
S="$(ciclo ya_propuesto)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "un PRD que ya tiene cambio no se vuelve a proponer: se propone el siguiente sin cambio"

repo_base otra_carpeta no
mkdir -p "$TMP/otra_carpeta/requisitos"
printf '# R\n' > "$TMP/otra_carpeta/requisitos/R1.md"
printf 'PRDS="requisitos"\nverificaciones() { :; }\n' > "$TMP/otra_carpeta/kit.conf"
( cd "$TMP/otra_carpeta" && git add kit.conf && git commit -qm conf )
S="$(ciclo otra_carpeta)"
igual "$(primera "$S")" "propone requisitos/R1.md"; caso $? \
    "la carpeta de PRDs sale de PRDS en kit.conf"

echo "▶ nada se aplica sin la aprobación del owner"

repo_base sin_aprobar no; prd sin_aprobar PRD1; prd sin_aprobar PRD2
cambio sin_aprobar uno PRD1 no 0; cambio sin_aprobar dos PRD2 no 0
S="$(ciclo sin_aprobar)"
[ "$(primera "$S")" = "espera-aprobación" ] && contiene "$S" "openspec/changes/uno" \
    && contiene "$S" "openspec/changes/dos"; caso $? \
    "todo propuesto y nada aprobado: espera al owner y lista los que esperan"

repo_base uno_aprobado no; prd uno_aprobado PRD1; prd uno_aprobado PRD2
cambio uno_aprobado uno PRD1 no 0; cambio uno_aprobado dos PRD2 si 0
S="$(ciclo uno_aprobado)"
igual "$(primera "$S")" "aplica openspec/changes/dos"; caso $? \
    "con uno aprobado, se aplica ese, aunque otro anterior espere"
cambio uno_aprobado tres PRD2 no 0
# Y fuera de la serie: sin `- PRD:`, aprobado o no, con un PRD que no está en la carpeta, y uno
# a medio proponer, sin `proposal.md`, que `aprueba.sh` no aprueba.
mkdir -p "$TMP/uno_aprobado/openspec/changes/suelto" "$TMP/uno_aprobado/openspec/changes/suelto-ya" \
    "$TMP/uno_aprobado/openspec/changes/a-medias"
printf 'schema: spec-driven\n' > "$TMP/uno_aprobado/openspec/changes/a-medias/.openspec.yaml"
printf '# P\n' > "$TMP/uno_aprobado/openspec/changes/suelto/proposal.md"
grep -v '^- PRD:' "$TMP/uno_aprobado/openspec/changes/dos/proposal.md" \
    > "$TMP/uno_aprobado/openspec/changes/suelto-ya/proposal.md"
cambio uno_aprobado renombrado PRD9 no 0
O="/ios-agent-kit:kit-aprueba"
S="$(ciclo uno_aprobado)"
contiene "$S" "sin aprobar; el owner teclea la línea de cada uno, una cada vez:" \
    && igual "$(printf '%s\n' "$S" | grep 'kit-aprueba' | tr '\n' '|')" \
             "   $O uno|   $O tres|   $O suelto|   $O renombrado|"; caso $? \
    "da entera, en su línea, la orden de cada activo sin aprobar, sea o no de la serie" \
    "navegacion-1b (Valet): el agente la compuso como /kit-aprueba <cambio>, que no existe"

echo "▶ al aplicar, recomienda el modelo de la sesión"

# Nacen de Valet, `cuarta-1-sin-sesion-no-sube-y-peso-maximo` (2026-12-17): aplicado en Sonnet costó
# un 44 % menos que en Opus, con un RED de seguridad de más; con `- Toca: seguridad`, habría sido Opus.
# modelo <repo> <tipo o vacío> [toca] — un PRD con un cambio aprobado de ese tipo, y el paso.
modelo() {
    repo_base "$1" no; prd "$1" PRD1; cambio "$1" cuarta-1 PRD1 si 0
    [ -n "$2" ] && printf -- '- Tipo: %s\n' "$2" >> "$TMP/$1/openspec/changes/cuarta-1/proposal.md"
    [ -n "${3:-}" ] && printf -- '- Toca: %s\n' "$3" >> "$TMP/$1/openspec/changes/cuarta-1/proposal.md"
    return 0
}
recomendado() { printf '%s\n' "$1" | grep '^   modelo recomendado: ' || true; }
modelo dominio dominio
S="$(ciclo dominio)"
igual "$(primera "$S")" "aplica openspec/changes/cuarta-1" \
    && igual "$(recomendado "$S")" "   modelo recomendado: sonnet (dominio)"; caso $? \
    "un cambio de dominio: Sonnet, y nombra el tipo"
modelo transversal transversal
igual "$(recomendado "$(ciclo transversal)")" "   modelo recomendado: opus (transversal)"; caso $? \
    "uno transversal: Opus"
modelo toca_seguridad dominio "seguridad"
igual "$(recomendado "$(ciclo toca_seguridad)")" "   modelo recomendado: opus (seguridad)"; caso $? \
    "de dominio, con «- Toca: seguridad»: Opus, y nombra «seguridad»"
modelo toca_las_dos interfaz "Seguridad, dinero"
igual "$(recomendado "$(ciclo toca_las_dos)")" "   modelo recomendado: opus (seguridad, dinero)"; caso $? \
    "con las dos en «- Toca:», Opus y las dos nombradas"
modelo sin_tipo "" "dinero"
S="$(ciclo sin_tipo)"
igual "$(primera "$S")" "aplica openspec/changes/cuarta-1" && igual "$(recomendado "$S")" ""; caso $? \
    "sin «- Tipo:», aplica y no recomienda nada, aunque lleve «- Toca:»"
modelo tipo_fuera otro
igual "$(recomendado "$(ciclo tipo_fuera)")" ""; caso $? \
    "con un tipo que no está en la tabla, tampoco"

# Lo cazó el revisor, ronda 1: solo se probaba el primer aprobado, no el que ya está en curso.
modelo en_curso dominio "dinero"
printf -- '- [x] 1.0 hecha\n' >> "$TMP/en_curso/openspec/changes/cuarta-1/tasks.md"
S="$(ciclo en_curso)"
contiene "$S" "(en curso:" && igual "$(recomendado "$S")" "   modelo recomendado: opus (dinero)"; caso $? \
    "el cambio en curso también lleva su recomendación"
modelo modelo_sin_aprobar dominio
sed '/^- Aprobado por el owner:/d' "$TMP/modelo_sin_aprobar/openspec/changes/cuarta-1/proposal.md" > "$TMP/p.n"
mv "$TMP/p.n" "$TMP/modelo_sin_aprobar/openspec/changes/cuarta-1/proposal.md"
S="$(ciclo modelo_sin_aprobar)"
igual "$(primera "$S")" "espera-aprobación" && igual "$(recomendado "$S")" ""; caso $? \
    "otra acción que no es aplica no recomienda modelo"

# La tabla de `docs/FLUJO.md` es el único sitio: una copia del kit con otro modelo para `interfaz`,
# uno que la tabla real no usa, para que el caso no dependa de lo que diga hoy.
K="$TMP/kit_tabla"; mkdir -p "$K/scripts" "$K/docs"
cp "$(dirname "$CIC")"/*.sh "$K/scripts/"
sed 's/^\(| \*\*interfaz\*\* | [^|]*| \)[^|]*|/\1haiku |/' "$(dirname "$CIC")/../docs/FLUJO.md" \
    > "$K/docs/FLUJO.md"
modelo tabla_cambiada interfaz
REAL="$(recomendado "$(ciclo tabla_cambiada)")"
[ -n "$REAL" ] && ! igual "$REAL" "   modelo recomendado: haiku (interfaz)" \
    && igual "$(recomendado "$( cd "$TMP/tabla_cambiada" && bash "$K/scripts/ciclo.sh" 2>&1 )")" \
        "   modelo recomendado: haiku (interfaz)"; caso $? \
    "cambiar el modelo en la tabla cambia lo que recomienda, sin tocar ningún script"

echo "▶ la aprobación la escribe /kit-aprueba"
# Por qué existe: en ValetLavanderia, medido el 2026-12-09, 53 de 58 aprobaciones las escribió el agente, y 12
# salieron de frases que no nombraban el cambio («aprobado, continua»). `aprueba.sh` lo hace el owner.
HOY0="$(date '+%Y-%m-%d')"
linea_hoy() { [ "$1" = "- Aprobado por el owner: $HOY0 · /ios-agent-kit:kit-aprueba" ] \
              || [ "$1" = "- Aprobado por el owner: $(date '+%Y-%m-%d') · /ios-agent-kit:kit-aprueba" ]; }

R=aprueba_sin_argumentos
repo_base $R no; prd $R PRD1; cambio $R uno PRD1 no 0
H="$(huella $R)"; S="$(aprueba $R)"; E=$?
[ "$E" -ne 0 ] && contiene "$S" "/ios-agent-kit:kit-aprueba uno" && contiene "$S" "Tab" \
    && [ "$H" = "$(huella $R)" ] \
    && igual "$(primera "$(ciclo $R)")" "espera-aprobación"; caso $? \
    "sin argumentos no escribe nada y lista los que esperan, con su comando" \
    "«escribelo tu y continua» (sexta-1): una aprobación sin cambio nombrado"
grep -qE '^!`.*\$ARGUMENTS \|\| true`$' "$(dirname "$APR")/../commands/kit-aprueba.md"; caso $? \
    "el comando tolera que aprueba.sh se niegue" \
    "«cayendo siempre en el error» (pantallas-pulido-1): con Intro en el menú, «Shell command failed»"

R=aprueba_uno_que_no_existe
repo_base $R no; prd $R PRD1; cambio $R pedidos-2c-listas PRD1 no 0
H="$(huella $R)"; S="$(aprueba $R pedidos-2c pedidos-9)"; E=$?
[ "$E" -ne 0 ] && contiene "$S" "«pedidos-9»" \
    && contiene "$S" "/ios-agent-kit:kit-aprueba pedidos-2c-listas" && [ "$H" = "$(huella $R)" ]; caso $? \
    "un cambio que no existe no deja aprobado a ninguno de los nombrados" \
    "una errata dejaba aprobado a medias el conjunto que el owner nombró"

R=aprueba_ya_aprobado
repo_base $R no; prd $R PRD1; cambio $R dos PRD1 si 0
H="$(huella $R)"; S="$(aprueba $R dos)"; E=$?
[ "$E" -eq 0 ] && [ "$H" = "$(huella $R)" ] && contiene "$S" "desde el 2026-11-26"; caso $? \
    "un cambio ya aprobado no se reescribe" \
    "repetir la aprobación duplicaba la línea"
# La marca hasta la 2.10.0, que sigue en los proyectos.
F="$TMP/$R/openspec/changes/dos/proposal.md"
L="$(cat "$F")"; printf '%s · /kit-aprueba\n' "$L" > "$F"
H="$(huella $R)"; S="$(aprueba $R dos)"; E=$?
[ "$E" -eq 0 ] && [ "$H" = "$(huella $R)" ] && contiene "$S" "desde el 2026-11-26" \
    && igual "$(primera "$(ciclo $R)")" "aplica openspec/changes/dos"; caso $? \
    "ni uno aprobado con la marca corta, que sigue contando como aprobado"

R=aprueba_archivado
repo_base $R no; prd $R PRD1; cambio $R viejo PRD1 no 0; archiva $R viejo; cambio $R uno PRD1 no 0
H="$(huella $R)"; S="$(aprueba $R uno viejo)"; E=$?
[ "$E" -ne 0 ] && contiene "$S" "«viejo» — está archivado" && [ "$H" = "$(huella $R)" ] \
    && ! grep -q 'Aprobado' "$TMP/$R"/openspec/changes/archive/*-viejo/proposal.md; caso $? \
    "un cambio archivado no se aprueba" \
    "un nombre archivado se trataba como nuevo"

R=aprueba_prefijo_ambiguo
repo_base $R no; prd $R PRD1; cambio $R pedidos-2-hojas PRD1 no 0; cambio $R pedidos-2-bis-ofertas PRD1 no 0
H="$(huella $R)"; S="$(aprueba $R pedidos-2)"; E=$?
[ "$E" -ne 0 ] && contiene "$S" "pedidos-2-hojas" && contiene "$S" "pedidos-2-bis-ofertas" \
    && [ "$H" = "$(huella $R)" ]; caso $? \
    "un prefijo con dos candidatos no aprueba ninguno" \
    "un nombre corto se resolvía al primero que casara"

# Uno de los dos sin salto de línea final: la línea tiene que ir en una propia.
R=aprueba_varios
repo_base $R no; prd $R PRD1; cambio $R pedidos-2c-listas PRD1 no 0; cambio $R pedidos-2d-hojas PRD1 no 0
F="$TMP/$R/openspec/changes/pedidos-2d-hojas/proposal.md"; printf '%s' "$(cat "$F")" > "$F"
S="$(aprueba $R pedidos-2c openspec/changes/pedidos-2d-hojas/)"; E=$?
F2="$TMP/$R/openspec/changes/pedidos-2c-listas/proposal.md"
[ "$E" -eq 0 ] && linea_hoy "$(tail -1 "$F")" && linea_hoy "$(tail -1 "$F2")" \
    && igual "$(tail -2 "$F" | head -1)" "- PRD: docs/prd/PRD1.md" \
    && igual "$(primera "$(ciclo $R)")" "aplica openspec/changes/pedidos-2c-listas"; caso $? \
    "varios a la vez: cada uno gana su línea, en una línea propia, y ciclo.sh da aplica" \
    "la aprobación la escribía el agente, cada vez de una forma"

R=aprueba_con_bitacora
repo_base $R no; prd $R PRD1; prd $R PRD2
cambio $R a PRD1 no 0; cambio $R b PRD1 no 0; cambio $R c PRD2 no 0
mkdir -p "$TMP/$R/openspec/changes/suelto"; printf '# P\n' > "$TMP/$R/openspec/changes/suelto/proposal.md"
bitacora $R "## 2026-12-02 10:00 · propone · docs/prd/PRD1.md"
S="$(aprueba $R a b c suelto)"; E=$?
B="$(cat "$TMP/$R/openspec/ciclo.md")"
[ "$E" -eq 0 ] && contiene "$B" "## 2026-12-02 10:00 · propone · docs/prd/PRD1.md" \
    && [ "$(grep -c ' · aprueba · ' "$TMP/$R/openspec/ciclo.md")" -eq 3 ] \
    && contiene "$B" " · aprueba · docs/prd/PRD1.md → openspec/changes/a, openspec/changes/b" \
    && contiene "$B" " · aprueba · docs/prd/PRD2.md → openspec/changes/c" \
    && contiene "$B" " · aprueba · sin PRD → openspec/changes/suelto" \
    && [ "$(grep -c '^- resultado: aprobado por el owner con /ios-agent-kit:kit-aprueba$' "$TMP/$R/openspec/ciclo.md")" -eq 3 ] \
    && ! contiene "$(ciclo $R)" "⚠"; caso $? \
    "con ciclo.md, una entrada aprueba por PRD" \
    "la bitácora inventaba acciones para aprobar: «acuerdo» (7) y «aprueba» (2), sin hora"

R=aprueba_sin_bitacora
repo_base $R no; prd $R PRD1; cambio $R uno PRD1 no 0
S="$(aprueba $R uno)"; E=$?
[ "$E" -eq 0 ] && linea_hoy "$(tail -1 "$TMP/$R/openspec/changes/uno/proposal.md")" \
    && [ ! -e "$TMP/$R/openspec/ciclo.md" ]; caso $? \
    "sin ciclo.md, no lo crea" \
    "fuera de un ciclo no hay bitácora que escribir"

echo "▶ el agente no escribe la aprobación: el hook"
# Por qué existe: en ValetLavanderia la escribía el agente, y la prosa de `/kit-ciclo` solo vale con
# `/kit-ciclo` cargado. Cada entrada tiene la forma que da Claude Code 2.1.348 al hook `PreToolUse`.
guarda() { printf '%s' "$1" | bash "$APR" --guarda 2>"$TMP/.err_guarda"; }
rechaza() { guarda "$1"; [ $? -eq 2 ] && grep -q '/ios-agent-kit:kit-aprueba' "$TMP/.err_guarda"; }
deja() { guarda "$1"; [ $? -eq 0 ] && [ ! -s "$TMP/.err_guarda" ]; }
PG='/r/openspec/changes/pedidos-2d-hojas-y-ofertas-de-hoy/proposal.md'
L='- Aprobado por el owner: 2026-12-16'

rechaza '{"tool_name":"Edit","cwd":"/r","tool_input":{"file_path":"'"$PG"'","old_string":"## Why","new_string":"## Why\n'"$L"'"}}'; caso $? \
    "rechaza un Edit que añade la línea al proposal.md, y el motivo nombra /kit-aprueba"
rechaza '{"tool_name":"Write","cwd":"/r","tool_input":{"file_path":"openspec/changes/nuevo/proposal.md","content":"# P\n\n'"$L"'\n"}}'; caso $? \
    "rechaza un Write de un proposal.md que trae la línea"
rechaza '{"tool_name":"MultiEdit","cwd":"/r","tool_input":{"file_path":"'"$PG"'","edits":[{"old_string":"a","new_string":"b"},{"old_string":"c","new_string":"c\n'"$L"'"}]}}'; caso $? \
    "rechaza un MultiEdit que la añade"
rechaza '{"tool_name":"Skill","tool_input":{"skill":"ios-agent-kit:kit-aprueba","args":"pedidos-2d"}}'; caso $? \
    "rechaza que el modelo lance /kit-aprueba, también cuando el owner lo nombra"
rechaza '{"tool_name":"Bash","tool_input":{"command":"bash \"/x/scripts/aprueba.sh\" pedidos-2d"}}'; caso $? \
    "rechaza un Bash que ejecuta aprueba.sh"
rechaza '{"tool_name":"Bash","tool_input":{"command":"printf -- \"'"$L"'\\n\" >> '"$PG"'"}}'; caso $? \
    "rechaza un Bash que lleva la línea con fecha"
deja '{"tool_name":"Edit","cwd":"/r","tool_input":{"file_path":"'"$PG"'","old_string":"'"$L"'\nx","new_string":"'"$L"'\ny"}}'; caso $? \
    "deja pasar un Edit de un acuerdo aprobado que conserva su línea"
deja '{"tool_name":"Edit","cwd":"/r","tool_input":{"file_path":"/r/openspec/changes/archive/2026-12-16-x/proposal.md","old_string":"a","new_string":"'"$L"'"}}'; caso $? \
    "deja pasar un proposal.md archivado"
deja '{"tool_name":"Skill","tool_input":{"skill":"ios-agent-kit:kit-ciclo"}}'; caso $? \
    "deja pasar otra skill"
deja '{"tool_name":"Bash","tool_input":{"command":"bash -n scripts/aprueba.sh"}}' \
    && deja '{"tool_name":"Bash","tool_input":{"command":"cat scripts/aprueba.sh"}}'; caso $? \
    "deja pasar un Bash que solo lee aprueba.sh (bash -n, cat)"
rechaza '{"tool_name":"Bash","tool_input":{"command":"bash -x scripts/aprueba.sh pedidos-2d"}}' \
    && rechaza '{"tool_name":"Bash","tool_input":{"command":"bash -- scripts/aprueba.sh pedidos-2d"}}'; caso $? \
    "rechaza ejecutar aprueba.sh con una opción delante que no sea -n (bash -x, bash --)"
deja '{"tool_name":"Bash","tool_input":{"command":"git commit -m \"fix(aprueba.sh): comprueba la escritura\""}}' \
    && deja '{"tool_name":"Bash","tool_input":{"command":"git commit -m \"$(cat <<'"'"'EOF'"'"'\nfix: la escribe `aprueba.sh`, que lo dice\n\nscripts/aprueba.sh: comprueba\nEOF\n)\""}}' \
    && deja '{"tool_name":"Bash","tool_input":{"command":"cat > notas.md <<'"'"'EOF'"'"'\n`aprueba.sh --guarda` rechaza\nEOF"}}'; caso $? \
    "deja pasar un commit o unas notas que solo citan aprueba.sh: (aprueba.sh), \`aprueba.sh\`, aprueba.sh:"
rechaza '{"tool_name":"Bash","tool_input":{"command":"cd /r && \"${CLAUDE_PLUGIN_ROOT}/scripts/aprueba.sh\" x"}}' \
    && rechaza '{"tool_name":"Bash","tool_input":{"command":"scripts/aprueba.sh>/dev/null"}}'; caso $? \
    "rechaza aprueba.sh al principio de una orden, sin bash (tras &&, o pegado a una redirección)"
rechaza '{"tool_name":"Bash","tool_input":{"command":"x=$(scripts/aprueba.sh x)"}}'; caso $? \
    "rechaza aprueba.sh dentro de \$(…)"
rechaza '{"tool_name":"Bash","tool_input":{"command":"source scripts/aprueba.sh x"}}' \
    && rechaza '{"tool_name":"Bash","tool_input":{"command":". scripts/aprueba.sh x"}}' \
    && rechaza '{"tool_name":"Bash","tool_input":{"command":"exec scripts/aprueba.sh x"}}'; caso $? \
    "rechaza aprueba.sh tras source, . o exec"
deja '{"tool_name":"Bash","tool_input":{"command":"cat scripts/ciclo.sh scripts/aprueba.sh"}}' \
    && deja '{"tool_name":"Bash","tool_input":{"command":"git add scripts/verifica-ciclo.sh scripts/aprueba.sh"}}' \
    && deja '{"tool_name":"Bash","tool_input":{"command":"git commit -m \"publish aprueba.sh\""}}'; caso $? \
    "deja pasar órdenes sobre varios scripts con aprueba.sh: en ciclo.sh o publish, sh no es la orden"
deja '' && deja 'aprueba, pero no es JSON'; caso $? \
    "sin JSON, o con uno que no se lee, deja pasar"

echo "▶ un cambio en curso cada vez"

repo_base a_medias no; prd a_medias PRD1; prd a_medias PRD2
cambio a_medias uno PRD1 si 0; cambio a_medias dos PRD2 si 1
S="$(ciclo a_medias)"
igual "$(primera "$S")" "aplica openspec/changes/dos"; caso $? \
    "uno a medias sigue antes que otro aprobado y anterior sin empezar"

echo "▶ lo que decide un humano se aparca"

repo_base aparcado no; prd aparcado PRD1
cambio aparcado uno PRD1 si 1 "RED del revisor"
S="$(ciclo aparcado)"
[ "$(primera "$S")" = "terminado" ] && contiene "$S" "openspec/changes/uno — RED del revisor"; caso $? \
    "un aparcado no se aplica, aunque esté a medias, y sale con su motivo"

repo_base dependencia no; prd dependencia PRD2; prd dependencia PRD3 docs/prd/PRD2.md
cambio dependencia dos PRD2 si 0 "cambio de alcance"; cambio dependencia tres PRD3 si 0
S="$(ciclo dependencia)"
[ "$(primera "$S")" = "terminado" ] && contiene "$S" "openspec/changes/tres — espera a: docs/prd/PRD2.md"; caso $? \
    "un PRD que depende de uno aparcado no se aplica, y dice de cuál espera"

repo_base dependencia_resuelta no; prd dependencia_resuelta PRD2; prd dependencia_resuelta PRD3 docs/prd/PRD2.md
cambio dependencia_resuelta dos PRD2 si 1; archiva dependencia_resuelta dos; auditado dependencia_resuelta PRD2 0
cambio dependencia_resuelta tres PRD3 si 0
S="$(ciclo dependencia_resuelta)"
igual "$(primera "$S")" "aplica openspec/changes/tres"; caso $? \
    "con la dependencia archivada, se aplica"

echo "▶ cada PRD resuelto se audita antes de seguir"

repo_base recien_resuelto no; prd recien_resuelto PRD1; prd recien_resuelto PRD2
cambio recien_resuelto uno PRD1 si 1; archiva recien_resuelto uno
S="$(ciclo recien_resuelto)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md"; caso $? \
    "un PRD recién resuelto se audita antes de proponer el siguiente"

repo_base dos_sin_auditar no; prd dos_sin_auditar PRD1; prd dos_sin_auditar PRD2
cambio dos_sin_auditar uno PRD1 si 1; archiva dos_sin_auditar uno
cambio dos_sin_auditar dos PRD2 si 1; archiva dos_sin_auditar dos
S="$(ciclo dos_sin_auditar)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md docs/prd/PRD2.md"; caso $? \
    "dos resueltos sin auditar: una sola acción los nombra a los dos"

repo_base cero_altos no; prd cero_altos PRD1; prd cero_altos PRD2
cambio cero_altos uno PRD1 si 1; archiva cero_altos uno; auditado cero_altos PRD1 0
S="$(ciclo cero_altos)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "auditado con 0 altos: sigue con lo siguiente"

repo_base altos_sin_proponer no; prd altos_sin_proponer PRD1; prd altos_sin_proponer PRD2
cambio altos_sin_proponer uno PRD1 si 1; archiva altos_sin_proponer uno; auditado altos_sin_proponer PRD1 2
S="$(ciclo altos_sin_proponer)"
igual "$(primera "$S")" "espera-auditoría docs/prd/PRD1.md"; caso $? \
    "con 2 altos sin la línea del owner, espera al owner y no propone"

repo_base altos_sin_aplicar no; prd altos_sin_aplicar PRD1; prd altos_sin_aplicar PRD2
cambio altos_sin_aplicar uno PRD1 si 1; archiva altos_sin_aplicar uno; auditado altos_sin_aplicar PRD1 2
cambio altos_sin_aplicar dos PRD2 si 0
S="$(ciclo altos_sin_aplicar)"
igual "$(primera "$S")" "espera-auditoría docs/prd/PRD1.md"; caso $? \
    "con 2 altos sin la línea del owner, espera al owner y no aplica el aprobado"

repo_base altos_vistos no; prd altos_vistos PRD1; prd altos_vistos PRD2
cambio altos_vistos uno PRD1 si 1; archiva altos_vistos uno; auditado altos_vistos PRD1 2 si
cambio altos_vistos dos PRD2 si 0
S="$(ciclo altos_vistos)"
igual "$(primera "$S")" "aplica openspec/changes/dos"; caso $? \
    "con la línea del owner, sigue"

repo_base altos_ilegibles no; prd altos_ilegibles PRD1; prd altos_ilegibles PRD2
cambio altos_ilegibles uno PRD1 si 1; archiva altos_ilegibles uno
printf -- '- Auditado: 2026-11-30\n' >> "$TMP/altos_ilegibles/docs/prd/PRD1.md"
S="$(ciclo altos_ilegibles)"
igual "$(primera "$S")" "espera-auditoría docs/prd/PRD1.md"; caso $? \
    "una «- Auditado:» sin altos que se lean cuenta como con altos: espera al owner"

repo_base sucio_sin_auditar no; prd sucio_sin_auditar PRD1
cambio sucio_sin_auditar uno PRD1 si 1; archiva sucio_sin_auditar uno
echo codigo > "$TMP/sucio_sin_auditar/codigo.txt"
S="$(ciclo sucio_sin_auditar)"
igual "$(primera "$S")" "revisa-árbol"; caso $? \
    "con código sin commitear se revisa el árbol antes de auditar"

repo_base en_curso_sin_auditar no; prd en_curso_sin_auditar PRD1; prd en_curso_sin_auditar PRD2
cambio en_curso_sin_auditar uno PRD1 si 1; archiva en_curso_sin_auditar uno
cambio en_curso_sin_auditar dos PRD2 si 1
S="$(ciclo en_curso_sin_auditar)"
igual "$(primera "$S")" "aplica openspec/changes/dos"; caso $? \
    "un cambio en curso se termina antes de auditar"

echo "▶ las auditorías saben cuándo parar"
# Por qué existe: en ValetLavanderia, la auditoría del PRD 09 abrió el 09b como PRD nuevo, la del
# 09b abrió el 09c, y así hasta el 09g y un cambio más: siete auditorías seguidas, la décima y la
# undécima sin ALTA ni MEDIA. Cada arreglo era un PRD, y un PRD resuelto se auditaba otra vez.

resuelto_con_rondas correccion_pide_ronda 1 0 2 1
arreglo correccion_pide_ronda arreglo1 PRD1 1 si archivado
S="$(ciclo correccion_pide_ronda)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md" && contiene "$S" "ronda 2 de docs/prd/PRD1.md" \
    && ! contiene "$S" "con tope"; caso $? \
    "un arreglo archivado pide la ronda 2 de su PRD, sin tope (el 09b–09g eran PRDs nuevos)"

resuelto_con_rondas ronda_limpia_no_pide_otra 1 0 0 0
S="$(ciclo ronda_limpia_no_pide_otra)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "una ronda limpia no pide otra: la serie sigue (la décima, sin ALTA ni MEDIA, abrió el 09f)"

resuelto_con_rondas una_limpia_y_una_correccion 1 0 0 0
arreglo una_limpia_y_una_correccion arreglo1 PRD1 1 si archivado
S="$(ciclo una_limpia_y_una_correccion)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md"; caso $? \
    "con una sola ronda limpia, un arreglo archivado pide otra (el 09f, abierto tras la décima)"

resuelto_con_rondas area_cerrada 2 0 0 0
arreglo area_cerrada arreglo2 PRD1 2 si archivado
S="$(ciclo area_cerrada)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "dos rondas limpias cierran el área: su arreglo ya no pide auditoría (el 09g pidió la duodécima)"

resuelto_con_rondas medias_ilegibles 0 0 0 0
auditado medias_ilegibles PRD1 0; arreglo medias_ilegibles arreglo1 PRD1 1 si archivado
auditado medias_ilegibles PRD1 0; arreglo medias_ilegibles arreglo2 PRD1 2 si archivado
S="$(ciclo medias_ilegibles)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md"; caso $? \
    "una «- Auditado:» sin medias no es limpia (las 23 de ValetLavanderia no las llevan)"

resuelto_con_rondas altos_de_la_ronda_nueva 0 0 0 0
ronda altos_de_la_ronda_nueva PRD1 1 0 0 si; arreglo altos_de_la_ronda_nueva arreglo1 PRD1 1 si archivado
ronda altos_de_la_ronda_nueva PRD1 1 0 0
S="$(ciclo altos_de_la_ronda_nueva)"
igual "$(primera "$S")" "espera-auditoría docs/prd/PRD1.md"; caso $? \
    "la línea del owner de la ronda 1 no cubre los altos de la 2 (el ALTA de la sexta tuvo la suya)"

resuelto_con_rondas altos_con_el_arreglo_propuesto 1 1 0 0
arreglo altos_con_el_arreglo_propuesto arreglo1 PRD1 1 no
S="$(ciclo altos_con_el_arreglo_propuesto)"
igual "$(primera "$S")" "espera-auditoría docs/prd/PRD1.md"; caso $? \
    "con el arreglo de un alto ya propuesto, el alto sin ver sigue parando (el 09b arreglaba el de la sexta)"

resuelto_con_rondas medias_no_paran 1 0 2 1
arreglo medias_no_paran arreglo1 PRD1 1 no
S="$(ciclo medias_no_paran)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "una ronda con medias y sin altos no para la serie (la séptima a la novena solo trajeron MEDIA y BAJA)"

echo "▶ el tope de rondas"
# Por qué existe: decisión del owner del 2026-12-09, «Sí, tope 3. Desde la tercera ronda una MEDIA
# va a deuda, salvo que pierda datos, cobre mal o sea de seguridad: esas abren cambio siempre.»
# Desde la tercera ronda, el arreglo solo pide otra si su ronda trajo un alto o una etiquetada.

resuelto_con_rondas tope_tras_una_limpia 4 0 2 1
arreglo tope_tras_una_limpia arreglo4 PRD1 4 si archivado
ronda tope_tras_una_limpia PRD1 0 0 0; arreglo tope_tras_una_limpia arreglo5 PRD1 5 si archivado
S="$(ciclo tope_tras_una_limpia)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "rondas 1 a 4 con medias y la 5 limpia: su arreglo no pide la sexta (el 09f pidió la undécima)"

resuelto_con_rondas tope_media_sin_etiqueta 2 0 2 1
ronda tope_media_sin_etiqueta PRD1 0 2 0; arreglo tope_media_sin_etiqueta arreglo3 PRD1 3 si archivado
S="$(ciclo tope_media_sin_etiqueta)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md"; caso $? \
    "una tercera ronda con medias sin etiquetar: su arreglo no pide la cuarta (el manifiesto de la novena)"

resuelto_con_rondas tope_media_etiquetada 3 0 2 1
arreglo tope_media_etiquetada arreglo3 PRD1 3 si archivado
S="$(ciclo tope_media_etiquetada)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md" && contiene "$S" "ronda 4 de docs/prd/PRD1.md · con tope"; caso $? \
    "una etiquetada en la tercera: su arreglo pide la cuarta (la octava: editar un cliente pisaba datos)"

resuelto_con_rondas tope_alto_en_la_cuarta 3 0 2 1
arreglo tope_alto_en_la_cuarta arreglo3 PRD1 3 si archivado
ronda tope_alto_en_la_cuarta PRD1 1 0 0 si; arreglo tope_alto_en_la_cuarta arreglo4 PRD1 4 si archivado
S="$(ciclo tope_alto_en_la_cuarta)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md" && contiene "$S" "ronda 5 de docs/prd/PRD1.md · con tope"; caso $? \
    "un alto en la cuarta: su arreglo pide la quinta (la cuarta del 08 trajo un ALTA)"

resuelto_con_rondas bajo_el_tope_no_mira_etiquetas 2 0 2 0
arreglo bajo_el_tope_no_mira_etiquetas arreglo2 PRD1 2 si archivado
S="$(ciclo bajo_el_tope_no_mira_etiquetas)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md" && contiene "$S" "ronda 3 de docs/prd/PRD1.md · con tope"; caso $? \
    "por debajo del tope las etiquetadas no cuentan, y la tercera va con tope (la séptima abrió el 09c)"

resuelto_con_rondas etiquetadas_ilegibles 2 0 2 1
printf -- '- Auditado: 2026-12-09 · 3 hallazgos, 0 altos, 2 medias\n' >> "$TMP/etiquetadas_ilegibles/docs/prd/PRD1.md"
arreglo etiquetadas_ilegibles arreglo3 PRD1 3 si archivado
S="$(ciclo etiquetadas_ilegibles)"
igual "$(primera "$S")" "audita docs/prd/PRD1.md"; caso $? \
    "una tercera ronda sin etiquetadas que se lean cuenta como con ellas (las 23 líneas no las llevan)"

echo "▶ un cambio que espera al owner no se aplica en bucle"
# Por qué existe: en ValetLavanderia, `ciclo.sh` daba `aplica pedidos-2b` —21 de 21 tareas, y las
# pruebas del owner pendientes desde el 2026-12-08— mientras se aplicaban por fuera `pedidos-2c`,
# `pedidos-2d` y `navegacion-2`. Quedaron cuatro cambios completos sin archivar.

# Mientras uno espera al owner no se empieza otro: el árbol y la marca de la rodaja son de uno solo.
R=espera_owner_no_empieza_otro
repo_base $R no; prd $R PRD1; prd $R PRD2
cambio $R uno PRD1 si todas; owner $R uno -; cambio $R dos PRD2 si 0
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-owner openspec/changes/uno" && contiene "$S" "esperan al owner:" \
    && contiene "$S" "2.1, en iPhone: la lista se guarda al volver — sin resultado" \
    && contiene "$S" "openspec/changes/dos — no se empieza mientras otro espera al owner"; caso $? \
    "solo le quedan pruebas del owner: sale con ellas en «esperan al owner:» y no se empieza otro (pedidos-2b)"

# La 1.1 de pedidos-2b era una prueba del owner a mitad del cambio, con trabajo detrás que dependía
# de ella («si el gesto no pregunta, se para ahí»): el ciclo no salta de más.
R=espera_owner_con_tarea_del_agente
repo_base $R no; prd $R PRD1; prd $R PRD2
cambio $R uno PRD1 si 1; owner $R uno -; cambio $R dos PRD2 si 0
S="$(ciclo $R)"
igual "$(primera "$S")" "aplica openspec/changes/uno"; caso $? \
    "con una tarea del agente abierta además de la del owner, el cambio sigue en curso (la 1.1 de pedidos-2b)"

# El 2026-12-08 por la noche, con pedidos-2b a 2e esperando, nada decía que la serie esperaba al owner.
R=espera_owner_sin_nada_mas
repo_base $R no; prd $R PRD1
cambio $R uno PRD1 si todas; owner $R uno -
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-owner openspec/changes/uno" && ! contiene "$S" "terminado"; caso $? \
    "sin nada más que hacer, espera al owner y no termina (pedidos-2b a 2e, la noche del 2026-12-08)"

# navegacion-2 se archivó por `aplica` en cuanto llegó la prueba de Android.
R=todas_hechas_aplica
repo_base $R no; prd $R PRD1; prd $R PRD2
cambio $R uno PRD1 si todas; owner $R uno x "2026-12-08 · iPhone 15 Pro · bien"; cambio $R dos PRD2 si 0
S="$(ciclo $R)"
igual "$(primera "$S")" "aplica openspec/changes/uno" \
    && contiene "$S" "todas sus tareas hechas: queda cerrar y archivar"; caso $? \
    "con la prueba contestada y todo hecho, sigue en curso y dice que queda archivar (navegacion-2)"

echo "▶ la bitácora lleva la hora del reloj"
# Por qué existe: en ValetLavanderia, la bitácora la escribía el agente de memoria. De 130 entradas,
# 16 sin hora, dos pares fuera de orden, horas que no casan con su commit y acciones que el ciclo no
# define, como «acuerdo» y «fuera del ciclo».

# La entrada de ds-3 dice 23:05, y su commit, 72876ce, es de las 16:53.
R=entrada_con_la_hora_del_reloj
repo_base $R no; prd $R PRD1
ANTES="$(cd "$TMP/$R" && git status --porcelain --untracked-files=all)"
H0="$(date '+%Y-%m-%d %H:%M')"
S="$(entrada $R aplica "docs/prd/PRD1.md → openspec/changes/uno")"; E=$?
H1="$(date '+%Y-%m-%d %H:%M')"
DESPUES="$(cd "$TMP/$R" && git status --porcelain --untracked-files=all)"
[ "$E" -eq 0 ] && [ "$ANTES" = "$DESPUES" ] \
    && { igual "$S" "## $H1 · aplica · docs/prd/PRD1.md → openspec/changes/uno" \
         || igual "$S" "## $H0 · aplica · docs/prd/PRD1.md → openspec/changes/uno"; }; caso $? \
    "--entrada imprime la cabecera con la hora del reloj y no escribe nada (ds-3: 23:05 contra 16:53)"

R=entrada_rechaza_una_accion_desconocida
repo_base $R no; prd $R PRD1
S="$(entrada $R acuerdo "docs/prd/PRD1.md")"; E=$?
[ "$E" -eq 1 ] && ! contiene "$S" "## " && contiene "$S" "propone" && contiene "$S" "espera-owner"; caso $? \
    "--entrada con una acción que no es del ciclo sale con 1 y dice cuáles hay («acuerdo», 7 veces)"

R=ultima_entrada_sin_hora
repo_base $R no; prd $R PRD1; prd $R PRD2
bitacora $R "## 2026-12-02 10:00 · propone · docs/prd/PRD1.md" "## 2026-12-03 · aplica · docs/prd/PRD1.md → openspec/changes/uno"
S="$(ciclo $R)"
igual "$(primera "$S")" "propone docs/prd/PRD1.md" \
    && contiene "$S" "⚠ la última entrada de openspec/ciclo.md no lleva fecha y hora"; caso $? \
    "una última entrada sin hora se avisa, y el paso es el de siempre (16 entradas sin hora)"

R=ultima_entrada_fuera_de_orden
repo_base $R no; prd $R PRD1; prd $R PRD2
bitacora $R "## 2026-12-03 23:05 · aplica · docs/prd/PRD1.md → openspec/changes/ds-3" \
    "## 2026-12-03 18:25 · aplica · docs/prd/PRD1.md → openspec/changes/ds-4"
S="$(ciclo $R)"
contiene "$S" "⚠ la última entrada de openspec/ciclo.md va antes que la de encima"; caso $? \
    "una última entrada anterior a la de encima se avisa (ds-4 a las 18:25 detrás de ds-3 a las 23:05)"

# Sin esto, un proyecto con historia mal escrita llevaría un aviso perpetuo que nadie puede arreglar.
R=historia_vieja_no_avisa
repo_base $R no; prd $R PRD1; prd $R PRD2
bitacora $R "## 2026-12-01 · acuerdo · docs/prd/PRD1.md" \
    "## 2026-12-03 23:05 · aplica · docs/prd/PRD1.md → openspec/changes/ds-3" \
    "## 2026-12-03 18:25 · aplica · docs/prd/PRD1.md → openspec/changes/ds-4" \
    "## fuera del ciclo" \
    "## 2026-12-05 09:00 · propone · docs/prd/PRD1.md" \
    "## 2026-12-05 09:40 · aplica · docs/prd/PRD1.md → openspec/changes/uno"
S="$(ciclo $R)"
! contiene "$S" "ciclo.md"; caso $? \
    "con la historia mal escrita y la última bien, no avisa de nada (las 130 de ValetLavanderia)"

echo "▶ un PRD con secciones repetidas no se propone"
# Por qué existe: en ValetLavanderia, `13-recogidas.md` repitió cinco secciones `##` desde f659eb4
# hasta que el owner las quitó a mano en a8b8f53, una semana después. Una de las dos mitades tenía
# la pregunta 3 respondida, y la otra, abierta.

R=prd_con_secciones_repetidas
repo_base $R no; mkdir -p "$TMP/$R/docs/prd"
cat > "$TMP/$R/docs/prd/PRD1.md" <<'EOF'
# PRD 1
## Qué quiero
La mitad buena.
### Criterios
## Fuera de alcance
Nada.
## Qué quiero
La otra mitad.
### Criterios
##   Fuera de alcance
EOF
repo_base prd_sin_repetidas no; mkdir -p "$TMP/prd_sin_repetidas/docs/prd"
cat > "$TMP/prd_sin_repetidas/docs/prd/PRD1.md" <<'EOF'
# PRD 1
Así se escribe una sección:
```markdown
## Qué quiero
```
## Qué quiero
### Criterios
### Criterios
EOF
S="$(ciclo $R)"; S2="$(ciclo prd_sin_repetidas)"
igual "$(primera "$S")" "propone docs/prd/PRD1.md" && contiene "$S" "⚠ el PRD repite secciones:" \
    && contiene "$S" "   ## Qué quiero" && contiene "$S" "   ## Fuera de alcance" && ! contiene "$S" "Criterios" \
    && igual "$(primera "$S2")" "propone docs/prd/PRD1.md" && ! contiene "$S2" "repite secciones"; caso $? \
    "un PRD que repite dos «##» se avisa con sus títulos, y uno que no repite, no (el 13, de f659eb4 a a8b8f53)"

echo "▶ un PRD con pantallas trae su maqueta"
# Por qué existe: en ValetLavanderia la interfaz se construyó antes que su maqueta. Las nueve pantallas
# se rehicieron en ds-5 cuando llegó (6 rondas del revisor), y cada estado que no estaba dibujado
# —teclado, cargando, vacío— costó una corrección después de probar en el iPhone.

# El teclado abierto del pedido llegó con la pantalla ya construida, y de ahí salió el trozo 4 de pedidos-2b.
R=maqueta_falta_un_estado
repo_base $R no; prd $R PRD1; design_system $R docs/DESIGN-SYSTEM.md; pantallas $R PRD1 Pedido
for e in "con datos" cargando error teclado; do maqueta $R PRD1 Pedido "$e"; done
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-maqueta docs/prd/PRD1.md" && contiene "$S" "esperan maqueta:" \
    && contiene "$S" "docs/prd/PRD1.md — Pedido · vacío: sin línea"; caso $? \
    "a una pantalla le falta un estado: espera su maqueta y dice cuál (el teclado del pedido, pedidos-2b)"

# La otra mitad del anterior: con cada estado dibujado, o con un motivo, se propone. Con `vacio` sin
# tilde y la línea con guion delante, como `Depende de:`.
R=maqueta_completa
repo_base $R no; prd $R PRD1; design_system $R docs/DESIGN-SYSTEM.md
printf -- '- Pantallas: Pedido\n' >> "$TMP/$R/docs/prd/PRD1.md"
maqueta $R PRD1 Pedido "con datos"; maqueta $R PRD1 Pedido vacio; maqueta $R PRD1 Pedido teclado
maqueta $R PRD1 Pedido cargando "no aplica: lee de memoria, no espera a la red"
maqueta $R PRD1 Pedido error "no aplica: no llama a nada que falle"
S="$(ciclo $R)"
igual "$(primera "$S")" "propone docs/prd/PRD1.md" && ! contiene "$S" "esperan maqueta"; caso $? \
    "con cada estado en disco, o «no aplica» con motivo, se propone (la otra mitad de pedidos-2b)"

# En el PRD 10, `referencias/maquetas/PedidoBuscando.png` no existe ni desde la raíz ni desde
# `docs/prd/`: está en `siguientes/referencias/`. Y el HTML del lienzo no es la maqueta.
R=maqueta_ruta_que_no_esta
repo_base $R no; prd $R PRD1; design_system $R docs/DESIGN-SYSTEM.md; pantallas $R PRD1 Pedido
maqueta $R PRD1 Pedido "con datos" referencias/maquetas/PedidoBuscando.png
mkdir -p "$TMP/$R/docs/prd/maquetas"; : > "$TMP/$R/docs/prd/maquetas/Pedido.dc.html"
maqueta $R PRD1 Pedido vacío docs/prd/maquetas/Pedido.dc.html
for e in cargando error teclado; do maqueta $R PRD1 Pedido "$e"; done
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-maqueta docs/prd/PRD1.md" \
    && contiene "$S" "Pedido · con datos: referencias/maquetas/PedidoBuscando.png no está" \
    && contiene "$S" "Pedido · vacío: docs/prd/maquetas/Pedido.dc.html no es un .png"; caso $? \
    "una maqueta citada que no está en disco, o que no es un PNG, cuenta como que falta (PedidoBuscando.png, PRD 10)"

# Sin fallo propio: cierra la salida que abre el caso de arriba. `con datos` es de donde sale el
# aspecto, un «no aplica» sin motivo no dice qué se decidió, y un estado de más lleva su ruta.
R=maqueta_no_aplica_que_no_vale
repo_base $R no; prd $R PRD1; design_system $R docs/DESIGN-SYSTEM.md; pantallas $R PRD1 Pedido
maqueta $R PRD1 Pedido "con datos" "no aplica: es una lista"
maqueta $R PRD1 Pedido vacío; maqueta $R PRD1 Pedido cargando; maqueta $R PRD1 Pedido teclado
maqueta $R PRD1 Pedido error "no aplica:"
maqueta $R PRD1 Pedido buscando "no aplica: no se busca"
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-maqueta docs/prd/PRD1.md" \
    && contiene "$S" "Pedido · con datos: no admite «no aplica»" \
    && contiene "$S" "Pedido · error: «no aplica» sin motivo" \
    && contiene "$S" "Pedido · buscando: solo los cinco estados admiten «no aplica»"; caso $? \
    "«con datos» no admite «no aplica», ni un estado de más, y un «no aplica» sin motivo cuenta como que falta"

# El PRD 03 siguió sin maqueta porque nadie preguntó si la tenía.
R=maqueta_sin_linea_pantallas
repo_base $R no; prd $R PRD1; prd $R PRD2; design_system $R docs/DESIGN-SYSTEM.md; pantallas $R PRD1 ninguna
S="$(ciclo $R)"
igual "$(primera "$S")" "propone docs/prd/PRD1.md" \
    && contiene "$S" "docs/prd/PRD2.md — le falta la línea «Pantallas:»"; caso $? \
    "con DESIGN_SYSTEM, un PRD sin «Pantallas:» espera, y uno con «Pantallas: ninguna» se propone (el PRD 03)"

# Sin fallo propio: lo encontró el revisor. Una línea a medio escribir no dice que no haya pantallas.
R=maqueta_pantallas_vacia
repo_base $R no; prd $R PRD1; prd $R PRD2; design_system $R docs/DESIGN-SYSTEM.md
printf 'Pantallas:\n' >> "$TMP/$R/docs/prd/PRD1.md"; pantallas $R PRD2 ","
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-maqueta docs/prd/PRD1.md docs/prd/PRD2.md" \
    && contiene "$S" "docs/prd/PRD2.md — le falta la línea «Pantallas:», con sus pantallas o «ninguna»"; caso $? \
    "un «Pantallas:» que no nombra nada ni dice «ninguna» cuenta como que falta"

# Sin fallo propio: lo encontró el revisor. Con una errata, el PRD del design system no se reconoce
# y se propondría sin maqueta, que es el PRD 03 otra vez: el ciclo lo avisa.
R=design_system_con_errata
repo_base $R no; prd $R 03-design-system; design_system $R docs/prd/03-design-sistem.md
pantallas $R 03-design-system ninguna
S="$(ciclo $R)"
contiene "$S" "⚠ DESIGN_SYSTEM nombra «docs/prd/03-design-sistem.md», que no existe"; caso $? \
    "una ruta de DESIGN_SYSTEM que no existe se avisa: una errata deja sin comprobar el PRD del design system"

# Sin fallo propio: lo encontró el revisor. El disco del Mac encuentra la ruta con otras mayúsculas,
# y la pantalla se aplicaba antes que el design system, que es ds-5 otra vez. La ruta se lee por su texto.
R=design_system_por_su_texto
repo_base $R no; prd $R 03-design-system; prd $R PRD2; design_system $R docs/prd/03-Design-System.md
pantallas $R 03-design-system ninguna; cambio $R ds 03-design-system no 0
pantallas $R PRD2 Pedido; cinco $R PRD2 Pedido; cambio $R dos PRD2 si 0
R2=design_system_barras_dobles
repo_base $R2 no; prd $R2 03-design-system; design_system $R2 docs/prd//03-design-system.md
pantallas $R2 03-design-system ninguna
R3=design_system_carpeta
repo_base $R3 no; prd $R3 PRD2; mkdir -p "$TMP/$R3/docs/ds"; printf '# DS\n' > "$TMP/$R3/docs/ds/README.md"
git -C "$TMP/$R3" add docs/ds; design_system $R3 docs/ds
pantallas $R3 PRD2 Pedido; cinco $R3 PRD2 Pedido; cambio $R3 dos PRD2 si 0
S="$(ciclo $R)"; S2="$(ciclo $R2)"; S3="$(ciclo $R3)"
# La mayúscula, también en la carpeta o en la extensión: el disco del Mac encuentra las tres.
design_system $R docs/PRD/03-design-system.md; S4="$(ciclo $R)"
design_system $R docs/prd/03-design-system.MD; S5="$(ciclo $R)"
! contiene "$(primera "$S")" "aplica" \
    && contiene "$S" "openspec/changes/dos — espera a: docs/prd/03-Design-System.md" \
    && contiene "$S" "⚠ DESIGN_SYSTEM nombra «docs/prd/03-Design-System.md», que no existe tal cual" \
    && ! contiene "$(primera "$S4")" "aplica" && contiene "$S4" "«docs/PRD/03-design-system.md», que no existe tal cual" \
    && ! contiene "$(primera "$S5")" "aplica" && contiene "$S5" "«docs/prd/03-design-system.MD», que no existe tal cual" \
    && igual "$(primera "$S2")" "espera-maqueta docs/prd/03-design-system.md" && ! contiene "$S2" "⚠ DESIGN_SYSTEM" \
    && contiene "$S3" "openspec/changes/dos — espera a: docs/ds" \
    && contiene "$S3" "⚠ DESIGN_SYSTEM nombra «docs/ds», que no existe tal cual"; caso $? \
    "una ruta de DESIGN_SYSTEM se lee por su texto: con otras mayúsculas o una carpeta espera y se avisa, y las barras dobles no cuentan"

# Las series que ya existen, la del propio kit incluida, no escriben `Pantallas:`. Pero sin
# DESIGN_SYSTEM una pantalla no tendría design system al que esperar.
R=maqueta_sin_design_system
repo_base $R no; prd $R PRD1; prd $R PRD2; pantallas $R PRD2 Pedido; cinco $R PRD2 Pedido
S="$(ciclo $R)"
igual "$(primera "$S")" "propone docs/prd/PRD1.md" \
    && contiene "$S" "docs/prd/PRD2.md — tiene pantallas y falta DESIGN_SYSTEM en kit.conf"; caso $? \
    "sin DESIGN_SYSTEM, un PRD sin «Pantallas:» se propone como hoy, y uno con pantallas espera a que se declare"

# El PRD 03 pidió «valores neutros y sobrios, fáciles de sustituir»: el design system se construyó sin maqueta.
R=maqueta_design_system_sin_ella
repo_base $R no; prd $R 01-design-system; design_system $R docs/prd/01-design-system.md
pantallas $R 01-design-system ninguna
R2=maqueta_design_system_con_ella
repo_base $R2 no; prd $R2 01-design-system; design_system $R2 docs/prd/01-design-system.md
pantallas $R2 01-design-system ninguna; maqueta $R2 01-design-system Componentes "con datos"
R3=maqueta_design_system_que_no_esta
repo_base $R3 no; prd $R3 01-design-system; design_system $R3 docs/prd/01-design-system.md
pantallas $R3 01-design-system ninguna; maqueta $R3 01-design-system Componentes "con datos" docs/prd/maquetas/no.png
S="$(ciclo $R)"; S2="$(ciclo $R2)"; S3="$(ciclo $R3)"
igual "$(primera "$S")" "espera-maqueta docs/prd/01-design-system.md" \
    && contiene "$S" "el PRD del design system no cita ninguna maqueta" \
    && igual "$(primera "$S2")" "propone docs/prd/01-design-system.md" \
    && contiene "$S3" "el PRD del design system no cita ninguna maqueta"; caso $? \
    "el PRD del design system sin ninguna maqueta que exista no se propone, y con una sí (el PRD 03)"

# ds-5 rehízo las nueve pantallas que se habían construido antes que el design system de la maqueta.
R=pantalla_antes_que_design_system
repo_base $R no; prd $R 01-design-system; prd $R PRD2; design_system $R docs/prd/01-design-system.md
pantallas $R PRD2 Pedido; cinco $R PRD2 Pedido
cambio $R ds 01-design-system no 0; cambio $R dos PRD2 si 0
R2=design_system_fuera_hecho
repo_base $R2 no; prd $R2 PRD2; design_system $R2 docs/DESIGN-SYSTEM.md
pantallas $R2 PRD2 Pedido; cinco $R2 PRD2 Pedido; cambio $R2 dos PRD2 si 0
R3=design_system_fuera_sin_hacer
repo_base $R3 no; prd $R3 PRD2; design_system $R3 docs/ds/ESTILO.md
pantallas $R3 PRD2 Pedido; cinco $R3 PRD2 Pedido; cambio $R3 dos PRD2 si 0
# Con dos, como el 03 y el 03b, espera a los dos: aquí el segundo está sin resolver.
R4=design_system_en_dos_prds
repo_base $R4 no; prd $R4 03-ds; prd $R4 03b-ds; prd $R4 PRD2; design_system $R4 docs/prd/03-ds.md docs/prd/03b-ds.md
cambio $R4 tres 03-ds si 1; archiva $R4 tres; auditado $R4 03-ds 0; cambio $R4 tresb 03b-ds no 0
pantallas $R4 PRD2 Pedido; cinco $R4 PRD2 Pedido; cambio $R4 dos PRD2 si 0
S="$(ciclo $R)"; S2="$(ciclo $R2)"; S3="$(ciclo $R3)"; S4="$(ciclo $R4)"
design_system $R4 docs/prd/03b-ds.md docs/prd/03-ds.md; S5="$(ciclo $R4)"
! contiene "$(primera "$S")" "aplica" \
    && contiene "$S" "openspec/changes/dos — espera a: docs/prd/01-design-system.md" \
    && igual "$(primera "$S2")" "aplica openspec/changes/dos" && ! contiene "$S2" "⚠ DESIGN_SYSTEM" \
    && contiene "$S3" "openspec/changes/dos — espera a: docs/ds/ESTILO.md" \
    && contiene "$S3" "⚠ DESIGN_SYSTEM nombra «docs/ds/ESTILO.md», que no existe" \
    && contiene "$S4" "openspec/changes/dos — espera a: docs/prd/03b-ds.md" \
    && contiene "$S5" "openspec/changes/dos — espera a: docs/prd/03b-ds.md"; caso $? \
    "una pantalla no se aplica hasta que el design system esté resuelto, todo él; uno de fuera de la serie, si existe (ds-5)"

# El PRD del design system puede tener pantallas propias, y no se espera a sí mismo.
R=design_system_con_pantallas
repo_base $R no; prd $R 01-ds; design_system $R docs/prd/01-ds.md
pantallas $R 01-ds Componentes; cinco $R 01-ds Componentes; cambio $R ds 01-ds si 0
S="$(ciclo $R)"
igual "$(primera "$S")" "aplica openspec/changes/ds" && ! contiene "$S" "bloqueados"; caso $? \
    "el PRD del design system con pantallas no se espera a sí mismo"

# El PRD 04, el cálculo del pedido, no tiene pantallas y no tenía por qué esperar a la maqueta del 03.
R=maqueta_no_frena_al_siguiente
repo_base $R no; prd $R PRD1; prd $R PRD2; design_system $R docs/DESIGN-SYSTEM.md
pantallas $R PRD1 Pedido; pantallas $R PRD2 ninguna
S="$(ciclo $R)"
igual "$(primera "$S")" "propone docs/prd/PRD2.md" && contiene "$S" "docs/prd/PRD1.md — Pedido · con datos: sin línea"; caso $? \
    "el que espera su maqueta no frena al siguiente, que se propone (el PRD 04)"

# Sin fallo propio: sin él, la serie se daría por acabada con PRDs sin proponer.
R=maqueta_nada_mas_que_hacer
repo_base $R no; prd $R PRD1; prd $R PRD3; design_system $R docs/DESIGN-SYSTEM.md
pantallas $R PRD1 ninguna; cambio $R uno PRD1 si 1; archiva $R uno; auditado $R PRD1 0
pantallas $R PRD3 Pedido
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-maqueta docs/prd/PRD3.md" && ! contiene "$S" "terminado"; caso $? \
    "sin nada más que hacer y un PRD esperando su maqueta, espera-maqueta, no terminado"

# Decisión del owner (2026-12-16): una prueba del owner desbloquea antes que una maqueta.
R=maqueta_despues_de_espera_owner
repo_base $R no; prd $R PRD1; prd $R PRD3; design_system $R docs/DESIGN-SYSTEM.md
pantallas $R PRD1 ninguna; cambio $R uno PRD1 si todas; owner $R uno -
pantallas $R PRD3 Pedido
S="$(ciclo $R)"
igual "$(primera "$S")" "espera-owner openspec/changes/uno" && contiene "$S" "esperan maqueta:" \
    && contiene "$S" "docs/prd/PRD3.md — Pedido"; caso $? \
    "con un cambio que espera al owner y un PRD su maqueta, primero espera-owner, con el PRD debajo"

echo "▶ la serie termina"

repo_base todo_hecho no; prd todo_hecho PRD1; prd todo_hecho PRD2
cambio todo_hecho uno PRD1 si 1; archiva todo_hecho uno; auditado todo_hecho PRD1 0
cambio todo_hecho dos PRD2 si 1; archiva todo_hecho dos; auditado todo_hecho PRD2 0
S="$(ciclo todo_hecho)"
[ "$(primera "$S")" = "terminado" ] && ! contiene "$S" "aparcados"; caso $? \
    "todo archivado: terminado, sin nada pendiente que listar"

echo "▶ solo lee"

ANTES="$(cd "$TMP/a_medias" && git status --porcelain --untracked-files=all)"
ciclo a_medias >/dev/null
DESPUES="$(cd "$TMP/a_medias" && git status --porcelain --untracked-files=all)"
[ "$ANTES" = "$DESPUES" ] && [ ! -e "$TMP/a_medias/.agent-kit" ]; caso $? \
    "preguntar no cambia el árbol ni crea .agent-kit/"

resumen "ciclo.sh"
