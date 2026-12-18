#!/usr/bin/env bash
# Banco de pruebas de `rodaja.sh`, y sobre todo de su modo `--entregado`.
# Por qué existe: `--entregado` es la ÚNICA fuente de evidencia del juez de aceptación; si se
# equivoca, el juez dictamina sobre otra cosa y su veredicto deja de significar nada.
#
# Uso:  bash scripts/verifica-rodaja.sh
#       ROD_BAJO_PRUEBA=<ruta> bash scripts/verifica-rodaja.sh   ← contra otra versión; la
#       copia va DENTRO de `scripts/`, porque rodaja.sh carga `lib-kit.sh` de su directorio.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-banco.sh"

ROD="${ROD_BAJO_PRUEBA:-$DIR/rodaja.sh}"
[ -f "$ROD" ] || { echo "no encuentro rodaja.sh en $ROD"; exit 2; }

# --- montaje ------------------------------------------------------------------------------

# cambio <repo> <nombre> <linea_de_tarea>
cambio() {
    mkdir -p "$1/openspec/changes/$2"
    printf '# P\n\n## Fuera de alcance\n\n- nada\n' > "$1/openspec/changes/$2/proposal.md"
    printf '# T\n\n- [x] 1. %s\n- [ ] 2. pendiente de %s\n' "$3" "$2" \
        > "$1/openspec/changes/$2/tasks.md"
}

commitea() { ( cd "$1" && git add -A >/dev/null 2>&1 && git commit -qm "$2" >/dev/null 2>&1 ); }

# entregado <repo> [ruta-del-cambio]
entregado() { ( cd "$1" && bash "$ROD" --entregado ${2:+"$2"} 2>&1 ); }

# revisada <repo> [args…] — marca como quien orquesta: antes, el hook guarda el informe del revisor
# con el veredicto de los argumentos, distinto en cada pasada para que ninguno se repita.
revisada() {
    local r="$1" a v=""; shift
    for a in "$@"; do case "$a" in GREEN|AMBER|RED) v="$a" ;; esac; done
    [ -z "$v" ] || guarda_informe "$r" reviewer \
        "Pasada $(od -An -N6 -tu8 /dev/urandom | tr -d ' ') del revisor."$'\n\n'"VERDICT: $v"
    ( cd "$r" && bash "$ROD" --revisada "$@" 2>&1 )
}

# 1. El proposal aún no está commiteado: es el caso NORMAL cuando se juzga, porque en este
#    flujo el commit es el último paso, posterior al juicio.
repo_base sin_commitear no
cambio "$TMP/sin_commitear" cambio-uno "hecha en el arbol"
echo "linea nueva" >> "$TMP/sin_commitear/base.txt"
echo "contenido" > "$TMP/sin_commitear/NuevoSinTrackear.txt"

# 2. Trabajo commiteado DESPUÉS del proposal: tiene que entrar en el juicio.
repo_base commiteado no
cambio "$TMP/commiteado" cambio-dos "hecha y commiteada"
commitea "$TMP/commiteado" propuesta
echo "codigo del cambio" > "$TMP/commiteado/src.txt"
commitea "$TMP/commiteado" trabajo

# 3. Lo mismo, pero renombrando el directorio del cambio a mitad.
repo_base renombrado no
cambio "$TMP/renombrado" cambio-viejo "hecha antes del renombrado"
commitea "$TMP/renombrado" propuesta
echo "codigo del cambio" > "$TMP/renombrado/src.txt"
commitea "$TMP/renombrado" trabajo
( cd "$TMP/renombrado" && git mv openspec/changes/cambio-viejo openspec/changes/cambio-nuevo )
commitea "$TMP/renombrado" renombra

# 4. Dos cambios abiertos a la vez, y se juzga el segundo por orden.
repo_base dos_activos no
cambio "$TMP/dos_activos" aaa-viejo "del viejo"
cambio "$TMP/dos_activos" zzz-nuevo "del nuevo"
commitea "$TMP/dos_activos" propuestas
echo "trabajo" > "$TMP/dos_activos/b.txt"

# 6. Una marca MÁS VIEJA que el cambio: se revisó algo, después se commiteó trabajo de otro
#    cambio sin pasar por el revisor, y después empezó este. Es lo que llegó a un proyecto
#    real: la rodaja de un cambio de 12 líneas traía 1847, casi todas de antes de empezarlo.
repo_base marca_vieja no
revisada "$TMP/marca_vieja" GREEN >/dev/null
echo "de otro cambio, anterior" > "$TMP/marca_vieja/ajeno.txt"
commitea "$TMP/marca_vieja" "trabajo de otro cambio"
cambio "$TMP/marca_vieja" cambio-seis "commiteada del seis"
commitea "$TMP/marca_vieja" "propuesta aparte, antes que el codigo"
echo "commiteado del cambio" > "$TMP/marca_vieja/src.txt"
commitea "$TMP/marca_vieja" "primera tarea"
echo "sin commitear del cambio" >> "$TMP/marca_vieja/base.txt"

# 7. Una marca DENTRO del cambio: es el uso normal, y no puede cambiar. Con ficheros
#    trackeados, porque `git stash create` no guarda los que están sin trackear.
repo_base marca_dentro no
cambio "$TMP/marca_dentro" cambio-siete "del siete"
commitea "$TMP/marca_dentro" propuesta
echo "tarea uno, ya revisada" >> "$TMP/marca_dentro/base.txt"
revisada "$TMP/marca_dentro" GREEN >/dev/null
echo "tarea dos, por revisar" >> "$TMP/marca_dentro/base.txt"

# 8. La propuesta SIN commitear, una marca, y después un commit del propio cambio: el principio
#    del cambio no se conoce, y si la marca se descartara ese commit no lo vería nadie.
repo_base prop_sin_commitear no
cambio "$TMP/prop_sin_commitear" cambio-ocho "del ocho"
revisada "$TMP/prop_sin_commitear" GREEN >/dev/null
echo "commiteado tras la marca" > "$TMP/prop_sin_commitear/src.txt"
( cd "$TMP/prop_sin_commitear" && git add src.txt >/dev/null 2>&1 && git commit -qm "tarea dos" >/dev/null 2>&1 )
echo "sin commitear" >> "$TMP/prop_sin_commitear/base.txt"

# 9. Un archivado entre la marca y el cambio siguiente, con la propuesta de este sin commitear.
#    El commit del archivado trae la spec que deja en `openspec/specs/` y código que el revisor
#    no vio. Llegó a un proyecto real dos veces: un revisor recibió 54 líneas de la spec del cambio
#    anterior, y en este repositorio, el 2026-11-28, cuatro cambios seguidos arrastraron al
#    siguiente lo que se arregló tras su última marca.
#
#    `archivado_tras_marca` <cerrado: si|no> — con «si», el anterior se cierra con `--cierra`
#    antes de commitear su archivado, como manda el flujo.
archivado_tras_marca() {
    local r="$TMP/$1"
    repo_base "$1" no
    cambio "$r" cambio-anterior "del anterior"
    revisada "$r" GREEN >/dev/null
    echo "codigo commiteado tras la marca" > "$r/hecho.txt"
    ( cd "$r" && git add hecho.txt )
    [ "$2" = si ] && ( cd "$r" && bash "$ROD" --cierra openspec/changes/cambio-anterior >/dev/null 2>&1 )
    (
        cd "$r" || exit 1
        mkdir -p openspec/changes/archive openspec/specs/capacidad
        mv openspec/changes/cambio-anterior openspec/changes/archive/
        printf '# capacidad Specification\n\nspec archivada del anterior\n' > openspec/specs/capacidad/spec.md
    )
    commitea "$r" "archiva el anterior"
    cambio "$r" cambio-siguiente "del siguiente"
    echo "codigo del siguiente" >> "$r/base.txt"
}
archivado_tras_marca archivado_tras_marca no
archivado_tras_marca archivado_cerrado si

# 5. Nada que juzgar: ningún cambio activo y el árbol limpio.
#
#    Ojo con lo que NO es este caso: un cambio cuyo proposal está commiteado y sin código
#    encima SÍ entrega algo —el propio acuerdo— y así tiene que verse. «Nada entregado» es
#    no tener ni eso.
repo_base nada no

# --- los casos ----------------------------------------------------------------------------

echo "▶ lo que el juez tiene que recibir"

S="$(entregado "$TMP/sin_commitear")"
contiene "$S" "LO ENTREGADO"; caso $? \
    "con el cambio sin commitear, entrega algo (no un diff vacío)"
contiene "$S" "NuevoSinTrackear.txt"; caso $? \
    "incluye los ficheros nuevos sin trackear"
# Solo la CABECERA, por lo mismo que el caso del cambio pedido: el `tasks.md` del cambio va
# sin trackear, así que el diff lo inlinea entero y las dos cadenas aparecen ahí. Mirando la
# salida completa, este caso pasaría aunque se borrara la cabecera entera.
CABECERA="$(printf '%s\n' "$S" | sed -n '1,/^LO ENTREGADO/p')"
contiene "$CABECERA" "TAREAS CERRADAS" && contiene "$CABECERA" "hecha en el arbol" \
    && contiene "$CABECERA" "TAREAS SIN CERRAR" && contiene "$CABECERA" "pendiente de cambio-uno"
caso $? "lista las tareas cerradas Y las que siguen abiertas"

S="$(entregado "$TMP/commiteado")"
contiene "$S" "codigo del cambio"; caso $? \
    "incluye lo commiteado después del proposal"

S="$(entregado "$TMP/nada")"
contiene "$S" "NADA ENTREGADO"; caso $? \
    "sin cambio activo y con el árbol limpio, lo dice en vez de callarse"

echo "▶ la rodaja del revisor"

# rodaja <repo> [args…]
rodaja() { local r="$1"; shift; ( cd "$r" && bash "$ROD" "$@" 2>&1 ); }

S="$(rodaja "$TMP/sin_commitear")"
contiene "$S" "RODAJA A REVISAR"; caso $? \
    "sin flag sigue siendo la rodaja del revisor"

echo "▶ con varios cambios activos, no elige"

S="$(rodaja "$TMP/dos_activos")"; COD=$?
if [ "$COD" -ne 0 ] && contiene "$S" "aaa-viejo" && contiene "$S" "zzz-nuevo" \
    && ! contiene "$S" "TAREAS" && ! contiene "$S" "RODAJA A REVISAR"; then
    caso 0 "con dos cambios activos y sin ruta, los nombra, pide cuál y para (cod $COD)"
else
    caso 1 "con dos cambios activos y sin ruta, los nombra, pide cuál y para (cod $COD)" \
        "elegía uno por su cuenta y avisaba: el revisor recibía las tareas de otro cambio"
fi

S="$(revisada "$TMP/dos_activos" GREEN)"; COD=$?
if [ "$COD" -ne 0 ] && [ ! -f "$TMP/dos_activos/.agent-kit/.ultima-revision" ]; then
    caso 0 "con dos cambios activos y sin ruta, --revisada no mueve la marca"
else
    caso 1 "con dos cambios activos y sin ruta, --revisada no mueve la marca" \
        "marcaba, y guardaba como revisadas las tareas de un cambio elegido por su cuenta"
fi

S="$(rodaja "$TMP/dos_activos" openspec/changes/zzz-nuevo)"
CABECERA="$(printf '%s\n' "$S" | sed -n '1,/^RODAJA A REVISAR/p')"
contiene "$CABECERA" "del nuevo" && ! contiene "$CABECERA" "del viejo"; caso $? \
    "con dos cambios activos y la ruta de uno, las tareas son las de ese" \
    "la ruta solo valía para --entregado: la rodaja listaba las tareas de otro cambio"

echo "▶ la rodaja es del cambio que se revisa"

S="$(rodaja "$TMP/marca_vieja")"
if contiene "$S" "commiteado del cambio" && contiene "$S" "sin commitear del cambio" \
    && ! contiene "$S" "de otro cambio, anterior"; then
    caso 0 "con una marca anterior al cambio, no trae lo commiteado antes de que empezara"
else
    caso 1 "con una marca anterior al cambio, no trae lo commiteado antes de que empezara" \
        "iba desde la marca, tuviera la edad que tuviera: el revisor pagaba el trabajo de otros cambios"
fi

S="$(rodaja "$TMP/marca_dentro")"
contiene "$S" "tarea dos, por revisar" && ! contiene "$S" "+tarea uno, ya revisada"; caso $? \
    "con una marca dentro del cambio, empieza en la marca" \
    "descartaba también las marcas buenas y volvía a traer lo ya revisado"

S="$(rodaja "$TMP/prop_sin_commitear")"
contiene "$S" "commiteado tras la marca"; caso $? \
    "con la propuesta sin commitear, lo commiteado tras la marca sigue en la rodaja" \
    "sin principio conocido tomaba HEAD de suelo y descartaba la marca: ese commit no lo veía nadie"

# Las dos mitades: la propuesta commiteada aparte (`marca_vieja`) y la que sigue sin trackear
# (`sin_commitear`). Y lo entregado, que SÍ la lleva: es la evidencia del juez.
S1="$(rodaja "$TMP/marca_vieja")"
S2="$(rodaja "$TMP/sin_commitear")"
S3="$(entregado "$TMP/sin_commitear")"
! contiene "$S1" "openspec/changes/" && ! contiene "$S2" "openspec/changes/" \
    && contiene "$S3" "openspec/changes/"; caso $? \
    "la rodaja no vuelca openspec/changes/, y lo entregado sí" \
    "volcaba la planificación entera: en la prueba real era el 91 % de lo que recibió el revisor"

S="$(rodaja "$TMP/archivado_tras_marca")"
if ! contiene "$S" "spec archivada del anterior" && contiene "$S" "codigo del siguiente"; then
    caso 0 "un archivado tras la marca no mete su spec en la rodaja del cambio siguiente"
else
    caso 1 "un archivado tras la marca no mete su spec en la rodaja del cambio siguiente" \
        "solo excluía openspec/changes/: el revisor recibía la spec que había dejado el archivado"
fi

# Ni el código que el revisor no vio: no es de este cambio. Se nombra, con sus números.
! contiene "$S" "+codigo commiteado tras la marca" \
    && contiene "$S" "cambio-anterior, archivado después de la última revisión, dejó sin revisar 1 líneas" \
    && contiene "$S" "hecho.txt"; caso $? \
    "y su código sin revisar no entra: se dice cuánto, de qué cambio y en qué ficheros" \
    "iba desde la marca vieja: el revisor siguiente recibía lo de otro cambio, sin su acuerdo"

S="$(rodaja "$TMP/archivado_cerrado")"
! contiene "$S" "dejó sin revisar" && ! contiene "$S" "+codigo commiteado tras la marca" \
    && contiene "$S" "codigo del siguiente"; caso $? \
    "un archivado cerrado con --cierra no avisa en la rodaja siguiente, y esta es solo suya"

# Lo que no tiene líneas que empiecen por una letra también es un cambio: viñetas de markdown,
# líneas vacías, un cambio de modo. Llegó en la ronda 1 de este mismo arreglo: contadas con un
# `grep`, sumaban 0 y el aviso callaba.
repo_base archivado_vinetas no
printf -- '- primera regla\n- segunda regla\n' > "$TMP/archivado_vinetas/doc.md"
printf '#!/bin/sh\n' > "$TMP/archivado_vinetas/paso.sh"
commitea "$TMP/archivado_vinetas" "doc y paso"
cambio "$TMP/archivado_vinetas" cambio-anterior "del anterior"
revisada "$TMP/archivado_vinetas" GREEN >/dev/null
printf -- '- primera regla\n- segunda regla, corregida\n\n- tercera regla\n' > "$TMP/archivado_vinetas/doc.md"
chmod +x "$TMP/archivado_vinetas/paso.sh"
(
    cd "$TMP/archivado_vinetas" || exit 1
    mkdir -p openspec/changes/archive
    mv openspec/changes/cambio-anterior openspec/changes/archive/
)
commitea "$TMP/archivado_vinetas" "archiva el anterior"
cambio "$TMP/archivado_vinetas" cambio-siguiente "del siguiente"
S="$(rodaja "$TMP/archivado_vinetas")"
contiene "$S" "dejó sin revisar 4 líneas" && contiene "$S" "doc.md" && contiene "$S" "paso.sh"; caso $? \
    "viñetas, líneas vacías y un cambio de modo también avisan, con su cuenta" \
    "contaba con grep '^[+-][^+-]': las viñetas y las vacías no sumaban, y el aviso callaba"

echo "▶ las rondas del revisor las anota el kit"

# Nacen del mismo día: en AppStarter y spm-pro el presupuesto se contaba de memoria y ninguna
# ronda del revisor quedaba escrita. Un repositorio por caso, con el cambio commiteado.
# ronda_repo <repo> [presupuesto] [tipo]
ronda_repo() {
    repo_base "$1" no
    cambio "$TMP/$1" cambio-r "de rondas"
    [ -n "${2:-}" ] && printf -- '- Presupuesto del revisor: %s ronda\n' "$2" \
        >> "$TMP/$1/openspec/changes/cambio-r/tasks.md"
    [ -n "${3:-}" ] && printf -- '- Tipo: %s\n' "$3" >> "$TMP/$1/openspec/changes/cambio-r/proposal.md"
    commitea "$TMP/$1" propuesta
}
CR=openspec/changes/cambio-r

ronda_repo sin_veredicto
ANTES="$(shasum "$TMP/sin_veredicto/$CR/tasks.md")"
S="$(revisada "$TMP/sin_veredicto" "$CR")"; COD=$?
if [ "$COD" -ne 0 ] && contiene "$S" "falta el veredicto" \
    && [ ! -f "$TMP/sin_veredicto/.agent-kit/.ultima-revision" ] \
    && [ "$ANTES" = "$(shasum "$TMP/sin_veredicto/$CR/tasks.md")" ]; then
    caso 0 "sin veredicto, --revisada falla sin marcar ni escribir nada"
else
    caso 1 "sin veredicto, --revisada falla sin marcar ni escribir nada" \
        "marcaba sin veredicto: la ronda no quedaba contada en ningún sitio"
fi

ronda_repo dos_rondas
revisada "$TMP/dos_rondas" "$CR" AMBER >/dev/null
echo "arreglo" >> "$TMP/dos_rondas/base.txt"
revisada "$TMP/dos_rondas" GREEN "$CR" >/dev/null
L="$(grep -E '^- Ronda [0-9]+ del revisor: ' "$TMP/dos_rondas/$CR/tasks.md")"
contiene "$L" "- Ronda 1 del revisor: AMBER" && contiene "$L" "- Ronda 2 del revisor: GREEN"; caso $? \
    "AMBER y luego GREEN dejan anotadas la ronda 1 y la ronda 2 en el acuerdo" \
    "las rondas no se anotaban: el presupuesto se contaba de memoria"

ronda_repo con_red
revisada "$TMP/con_red" "$CR" GREEN >/dev/null
MARCA_ANTES="$(cat "$TMP/con_red/.agent-kit/.ultima-revision" 2>/dev/null)"
echo "lo que el revisor rechaza" >> "$TMP/con_red/base.txt"
S="$(revisada "$TMP/con_red" "$CR" RED)"
if [ -n "$MARCA_ANTES" ] && [ "$MARCA_ANTES" = "$(cat "$TMP/con_red/.agent-kit/.ultima-revision")" ] \
    && grep -qE '^- Ronda 2 del revisor: RED' "$TMP/con_red/$CR/tasks.md" \
    && contiene "$(rodaja "$TMP/con_red" "$CR")" "lo que el revisor rechaza"; then
    caso 0 "con RED se anota la ronda y la marca no se mueve"
else
    caso 1 "con RED se anota la ronda y la marca no se mueve" \
        "con RED solo lo decía la prosa de /kit-revisa: el script marcaba igual"
fi

ronda_repo presupuesto_uno 1
S="$(revisada "$TMP/presupuesto_uno" "$CR" AMBER)"
contiene "$S" "ronda 1 de 1: presupuesto agotado"; caso $? \
    "la ronda que alcanza el presupuesto lo dice agotado" \
    "nada decía que el presupuesto se había agotado"

ronda_repo sin_presupuesto
S="$(revisada "$TMP/sin_presupuesto" "$CR" GREEN)"
contiene "$S" "sin presupuesto declarado"; caso $? \
    "un acuerdo sin presupuesto lo dice, en vez de suponer uno" \
    "sin línea de presupuesto se callaba"

# Nacen de ValetLavanderia, medido el 2026-12-09: 42 de sus 55 cambios declararon 2 rondas fuera
# cual fuera su tipo, y 12 lo superaron. Leen la tabla del `docs/FLUJO.md` real: si cambia de forma, se ponen en rojo.
ronda_repo tipo_sin_presupuesto "" interfaz
S="$(revisada "$TMP/tipo_sin_presupuesto" "$CR" GREEN)"
if contiene "$S" "sin presupuesto declarado" && contiene "$S" "interfaz, da 3" \
    && contiene "$S" "«- Presupuesto del revisor: 3 rondas»" \
    && ! grep -qE '^- Presupuesto del revisor:' "$TMP/tipo_sin_presupuesto/$CR/tasks.md" \
        "$TMP/tipo_sin_presupuesto/$CR/proposal.md"; then
    caso 0 "con tipo y sin presupuesto, dice la cifra del tipo"
else
    caso 1 "con tipo y sin presupuesto, dice la cifra del tipo" \
        "el tipo no decía nada: el presupuesto se escribía de memoria"
fi

ronda_repo tipo_fuera "" otro
S="$(revisada "$TMP/tipo_fuera" "$CR" GREEN)"
if contiene "$S" "sin presupuesto declarado" && contiene "$S" "«otro», no está en la tabla" \
    && ! printf '%s\n' "$S" | grep -qE 'Presupuesto del revisor: [0-9]'; then
    caso 0 "un tipo que no está en la tabla lo dice y no sugiere nada"
else
    caso 1 "un tipo que no está en la tabla lo dice y no sugiere nada" \
        "un tipo mal escrito se callaba, o sugería una cifra que no es de nadie"
fi

ronda_repo tipo_distinto 2 transversal
S="$(revisada "$TMP/tipo_distinto" "$CR" AMBER)"
contiene "$S" "ronda 1 de 2." && contiene "$S" "transversal, da 4"; caso $? \
    "en la ronda 1, un presupuesto distinto del de su tipo se dice" \
    "un transversal declaraba 2 rondas y nadie lo decía hasta agotarlas"

echo "arreglo" >> "$TMP/tipo_distinto/base.txt"
S="$(revisada "$TMP/tipo_distinto" "$CR" GREEN)"
if contiene "$S" "ronda 2 de 2" && ! contiene "$S" "transversal"; then
    caso 0 "la ronda 2 no lo repite"
else
    caso 1 "la ronda 2 no lo repite" "repetirlo en cada ronda es ruido: a partir de la 1 lo decide el owner"
fi

echo "▶ la ronda trae su informe"

# Nacen de ValetLavanderia, el 2026-12-17: el modo automático bloqueó dos veces que el agente
# escribiera `.agent-kit/revisor.txt`, porque así fabricaba su propia prueba. El informe lo guarda
# el hook (`informes.sh`), y `--revisada` lo lee en todo proyecto.
# marca <repo> [args…] — marca sin que el hook guarde nada antes.
marca() { local r="$1"; shift; ( cd "$r" && bash "$ROD" --revisada "$@" 2>&1 ); }
# sin_anotar <repo> <huella de tasks.md antes> — ni ronda anotada ni marca puesta.
sin_anotar() {
    [ ! -f "$TMP/$1/.agent-kit/.ultima-revision" ] && [ "$2" = "$(shasum "$TMP/$1/$CR/tasks.md")" ]
}

ronda_repo sin_informe
ANTES="$(shasum "$TMP/sin_informe/$CR/tasks.md")"
S="$(marca "$TMP/sin_informe" "$CR" AMBER)"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "Lo guarda un hook" && sin_anotar sin_informe "$ANTES"; caso $? \
    "sin informe guardado no se anota la ronda ni se marca, y dice que lo guarda el hook" \
    "el veredicto era el que tecleara quien orquesta"

ronda_repo con_flag
ANTES="$(shasum "$TMP/con_flag/$CR/tasks.md")"
guarda_informe "$TMP/con_flag" reviewer "VERDICT: AMBER"
S="$(marca "$TMP/con_flag" "$CR" AMBER --informe .agent-kit/revisor.txt)"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "--informe ya no existe" && sin_anotar con_flag "$ANTES"; caso $? \
    "--informe se rechaza: un informe de otro fichero lo pudo escribir quien orquesta" \
    "--informe leía el fichero que le dieran"

ronda_repo tocado
ANTES="$(shasum "$TMP/tocado/$CR/tasks.md")"
guarda_informe "$TMP/tocado" reviewer "Lo que rompe: el guardián deja pasar un Write."$'\n\n'"VERDICT: AMBER"
sed 's/^VERDICT: AMBER$/VERDICT: GREEN/' "$TMP/tocado/.agent-kit/revisor.txt" > "$TMP/tocado.txt"
mv "$TMP/tocado.txt" "$TMP/tocado/.agent-kit/revisor.txt"
S="$(marca "$TMP/tocado" "$CR" GREEN)"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "sha256" && sin_anotar tocado "$ANTES"; caso $? \
    "un informe tocado después del hook no se anota: su sha256 ya no es el de su cabecera" \
    "un AMBER cambiado a mano por GREEN se anotaba"

ronda_repo otro_veredicto
ANTES="$(shasum "$TMP/otro_veredicto/$CR/tasks.md")"
guarda_informe "$TMP/otro_veredicto" reviewer "VERDICT: AMBER"
S="$(marca "$TMP/otro_veredicto" "$CR" GREEN)"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "AMBER" && sin_anotar otro_veredicto "$ANTES"; caso $? \
    "un veredicto en el informe distinto del argumento no se anota, también sin NORMAS" \
    "se anotaba el veredicto del argumento aunque el informe dijera otro"

ronda_repo reusado
guarda_informe "$TMP/reusado" reviewer "VERDICT: AMBER"
marca "$TMP/reusado" "$CR" AMBER >/dev/null
echo "arreglo" >> "$TMP/reusado/base.txt"
ANTES="$(shasum "$TMP/reusado/$CR/tasks.md")"
S="$(marca "$TMP/reusado" "$CR" AMBER)"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "ya lo citó" && [ "$ANTES" = "$(shasum "$TMP/reusado/$CR/tasks.md")" ]; caso $? \
    "el informe que ya citó una ronda no anota otra: es de una pasada anterior" \
    "la ronda 2 se marcaba con el informe de la 1"

# El sufijo, con el informe entregado por `SubagentHandback`: la huella es la de lo entregado.
ronda_repo sin_normas
guarda_informe "$TMP/sin_normas" reviewer "Nada rompe."$'\n\n'"VERDICT: AMBER" entrega
H="$(printf '%s' "Nada rompe."$'\n\n'"VERDICT: AMBER" | shasum -a 256 | cut -c1-8)"
S="$(marca "$TMP/sin_normas" "$CR" AMBER)"; COD=$?
L="$(grep -E '^- Ronda 1 del revisor: ' "$TMP/sin_normas/$CR/tasks.md")"
[ "$COD" -eq 0 ] && contiene "$L" "- Ronda 1 del revisor: AMBER · acuerdo " && ! contiene "$L" "normas" \
    && contiene "$L" " · informe $H" && [ -f "$TMP/sin_normas/.agent-kit/.ultima-revision" ]; caso $? \
    "sin NORMAS, la ronda se anota y se marca con «· informe <huella>», la de lo entregado"

# Nacen de `pedidos-2`, en ValetLavanderia: tres rondas del revisor (AMBER, AMBER, GREEN) y ninguna
# dijo nada de capas, con seis normas suyas en la doc. Con `NORMAS` declaradas, la ronda solo se
# anota si el informe responde de cada una.
normas_repo() {
    ronda_repo "$1"
    printf '## Normas\n\n- **N1.** La View no referencia Logic ni Service.\n- **N2.** Toda la lógica de negocio está en la Logic.\n- **N3.** La Logic no importa Compose.\n' \
        > "$TMP/$1/AGENTS.md"
    printf 'verificaciones() { :; }\nNORMAS="AGENTS.md#Normas"\n' > "$TMP/$1/kit.conf"
    commitea "$TMP/$1" normas
}
# informe <repo> <veredicto> <línea de norma>… — el hook guarda un informe del revisor con su bloque
# NORMAS.
informe() {
    local r="$1" v="$2"; shift 2
    guarda_informe "$r" reviewer "Lo que rompe: nada que bloquee."$'\n\n'"NORMAS:"$'\n'"$(printf '%s\n' "$@")"$'\n\n'"VERDICT: $v"
}

normas_repo falta_norma
ANTES="$(shasum "$TMP/falta_norma/$CR/tasks.md")"
informe "$TMP/falta_norma" AMBER "N1 · cumple" "N2 · no aplica"
S="$(marca "$TMP/falta_norma" "$CR" AMBER)"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "N3" && sin_anotar falta_norma "$ANTES"; caso $? \
    "un informe al que le falta una norma no se anota, y la nombra" \
    "una norma sin responder pasaba igual"

normas_repo sin_sitio
ANTES="$(shasum "$TMP/sin_sitio/$CR/tasks.md")"
informe "$TMP/sin_sitio" AMBER "N1 · cumple" "N2 · incumple · decide el origen" "N3 · no aplica"
S1="$(marca "$TMP/sin_sitio" "$CR" AMBER)"; C1=$?
informe "$TMP/sin_sitio" GREEN "N1 · cumple" "N2 · incumple · src/AViewModel.kt:3 · decide el origen" "N3 · no aplica"
S2="$(marca "$TMP/sin_sitio" "$CR" GREEN)"; C2=$?
[ "$C1" -ne 0 ] && contiene "$S1" "N2" && [ "$C2" -ne 0 ] && contiene "$S2" "GREEN" \
    && sin_anotar sin_sitio "$ANTES"; caso $? \
    "un incumple sin fichero:línea, o un incumple con GREEN, no se anota" \
    "un incumple sin sitio, o dado por bueno, se anotaba"

# La ronda con su sufijo, y la siguiente: cuenta 2, y la huella de la ronda 1 se lee igual.
normas_repo completo
informe "$TMP/completo" AMBER "N1 · cumple" \
    "N2 · incumple · src/NuevoPedidoViewModel.kt:261 · decide el origen del pedido" "N3 · no aplica"
marca "$TMP/completo" "$CR" AMBER >/dev/null
echo "arreglo" >> "$TMP/completo/base.txt"
informe "$TMP/completo" GREEN "N1 · cumple" "N2 · cumple" "N3 · no aplica"
marca "$TMP/completo" GREEN "$CR" >/dev/null
L="$(grep -E '^- Ronda [0-9]+ del revisor: ' "$TMP/completo/$CR/tasks.md")"
LEIDO="$( cd "$TMP/completo" && . "$(dirname "$ROD")/lib-kit.sh" && { rondas_cambio "$CR"; true; } \
          && printf '%s %s %s' "$REV_N" "$REV_ULTIMO" "$([ "$REV_HUELLA1" = "$(huella_acuerdo "$CR")" ] && echo igual)" )"
contiene "$L" "- Ronda 1 del revisor: AMBER · acuerdo " && contiene "$L" " · normas: 3, 1 incumple · informe " \
    && contiene "$L" "- Ronda 2 del revisor: GREEN · acuerdo " && contiene "$L" " · normas: 3, 0 incumple · informe " \
    && [ -f "$TMP/completo/.agent-kit/.ultima-revision" ] && [ "$LEIDO" = "2 GREEN igual" ]; caso $? \
    "un informe completo se anota con «· normas: N, M incumple», y la ronda siguiente cuenta 2 con la huella de la 1" \
    "la ronda no decía de cuántas normas había respondido el revisor"

echo "▶ la ronda del juez la anota el kit"

# Nacen de lo mismo que el informe del revisor (ValetLavanderia, 2026-12-17): la línea del juez la
# escribía quien orquesta, con el veredicto que dijera.
# juzga <repo> [args…]
juzga() { local r="$1"; shift; ( cd "$r" && bash "$ROD" --juzgada "$@" 2>&1 ); }

ronda_repo juez
guarda_informe "$TMP/juez" aceptacion "Falta el criterio 3."$'\n\n'"**VERDICT: DEVUELTO.**"
S1="$(juzga "$TMP/juez" "$CR" sí)"; C1=$?
guarda_informe "$TMP/juez" aceptacion "El diff hace algo que nadie pidió."$'\n\n'"VERDICT: ACUERDO-ROTO"
S2="$(juzga "$TMP/juez" pedido "$CR")"; C2=$?
L="$(grep -E '^- Ronda [0-9]+ del juez: ' "$TMP/juez/$CR/tasks.md")"
LEIDO="$( cd "$TMP/juez" && . "$(dirname "$ROD")/lib-kit.sh" && { rondas_cambio "$CR"; true; } \
          && printf '%s %s' "$JUEZ_N" "$JUEZ_ULTIMO" )"
[ "$C1" -eq 0 ] && [ "$C2" -eq 0 ] && contiene "$L" "- Ronda 1 del juez: DEVUELTO · comportamiento: sí · informe " \
    && contiene "$L" "- Ronda 2 del juez: ACUERDO-ROTO · comportamiento: se pidió y no se hizo · informe " \
    && [ "$LEIDO" = "2 ACUERDO-ROTO" ]; caso $? \
    "--juzgada escribe la línea con el veredicto del informe, el comportamiento y la huella, y se cuenta" \
    "la línea del juez la escribía quien orquesta"

ronda_repo juez_mal
ANTES="$(shasum "$TMP/juez_mal/$CR/tasks.md")"
S1="$(juzga "$TMP/juez_mal" "$CR" no)"; C1=$?
guarda_informe "$TMP/juez_mal" aceptacion "VERDICT: ACEPTADO"
juzga "$TMP/juez_mal" "$CR" no >/dev/null
DESPUES="$(shasum "$TMP/juez_mal/$CR/tasks.md")"
S2="$(juzga "$TMP/juez_mal" "$CR" no)"; C2=$?
S3="$(juzga "$TMP/juez_mal" "$CR")"; C3=$?
guarda_informe "$TMP/juez_mal" aceptacion "VERDICT: DEVUELTO"
S4="$(juzga "$TMP/juez_mal" "$CR" quizá)"; C4=$?
cp "$TMP/juez_mal/.agent-kit/aceptacion.txt" "$TMP/juez_mal.txt"
sed 's/^VERDICT: DEVUELTO$/VERDICT: ACEPTADO/' "$TMP/juez_mal.txt" > "$TMP/juez_mal/.agent-kit/aceptacion.txt"
S5="$(juzga "$TMP/juez_mal" "$CR" no)"; C5=$?
[ "$C1" -ne 0 ] && contiene "$S1" "Lo guarda un hook" && [ "$ANTES" != "$DESPUES" ] \
    && [ "$C2" -ne 0 ] && contiene "$S2" "ya lo citó" && [ "$C3" -ne 0 ] && contiene "$S3" "sí|no|pedido" \
    && [ "$C4" -ne 0 ] && contiene "$S4" "«quizá» no es sí, no ni pedido" \
    && [ "$C5" -ne 0 ] && contiene "$S5" "sha256" \
    && [ "$DESPUES" = "$(shasum "$TMP/juez_mal/$CR/tasks.md")" ]; caso $? \
    "--juzgada no escribe sin informe, con uno ya citado o tocado, ni sin un comportamiento válido" \
    "la línea del juez se escribía con cualquier veredicto"

echo "▶ al cerrar, lo que queda sin revisar se escribe en el acuerdo"

# rondas_y_huella <repo> <cambio> → «REV_N huella», con la lib de la versión bajo prueba. Sin
# encadenar con `&&`: con `pipefail`, `rondas_cambio` sale con 1 si no hay presupuesto, y la cadena
# se cortaba sin imprimir nada, así que dos vacíos se daban por iguales.
rondas_y_huella() {
    ( cd "$1" || exit 9
      # shellcheck source=/dev/null
      . "$(dirname "$ROD")/lib-kit.sh"
      rondas_cambio "$2"
      printf '%s %s\n' "$REV_N" "$(huella_acuerdo "$2")" )
}

ronda_repo cierra_nada
revisada "$TMP/cierra_nada" "$CR" GREEN >/dev/null
ANTES="$(shasum "$TMP/cierra_nada/$CR/tasks.md")"
S="$(rodaja "$TMP/cierra_nada" --cierra "$CR")"; COD=$?
[ "$COD" -eq 0 ] && contiene "$S" "nada sin revisar" \
    && [ "$ANTES" = "$(shasum "$TMP/cierra_nada/$CR/tasks.md")" ]; caso $? \
    "--cierra sin nada desde la marca lo dice, no escribe en el acuerdo y sale con 0"

ronda_repo cierra_algo
revisada "$TMP/cierra_algo" "$CR" AMBER >/dev/null
echo "arreglo de prosa tras el AMBER" >> "$TMP/cierra_algo/base.txt"
echo "otra linea del arreglo" >> "$TMP/cierra_algo/base.txt"
RH_ANTES="$(rondas_y_huella "$TMP/cierra_algo" "$CR")"
S="$(rodaja "$TMP/cierra_algo" --cierra "$CR")"
grep -qx -- '- Sin revisar al cerrar: 2 líneas · base.txt' "$TMP/cierra_algo/$CR/tasks.md" \
    && contiene "$(rodaja "$TMP/cierra_algo" "$CR")" "Nada nuevo que revisar"; caso $? \
    "--cierra con líneas desde la marca las anota con sus ficheros, y la rodaja siguiente sale vacía" \
    "lo arreglado tras la última marca se archivaba sin que el acuerdo lo dijera"

igual() { [ "$1" = "$2" ]; }
[ -n "$RH_ANTES" ] && igual "$RH_ANTES" "$(rondas_y_huella "$TMP/cierra_algo" "$CR")"; caso $? \
    "la línea de --cierra no es una ronda: las rondas y la huella del acuerdo son las de antes"

repo_base cierra_sin_tareas no
mkdir -p "$TMP/cierra_sin_tareas/$CR"
printf '# P\n\n## Fuera de alcance\n\n- nada\n' > "$TMP/cierra_sin_tareas/$CR/proposal.md"
commitea "$TMP/cierra_sin_tareas" propuesta
revisada "$TMP/cierra_sin_tareas" "$CR" GREEN >/dev/null
echo "arreglo sin lista de tareas" >> "$TMP/cierra_sin_tareas/base.txt"
RH_ANTES="$(rondas_y_huella "$TMP/cierra_sin_tareas" "$CR")"
rodaja "$TMP/cierra_sin_tareas" --cierra "$CR" >/dev/null
grep -q -- '^- Sin revisar al cerrar: 1 líneas · base.txt' "$TMP/cierra_sin_tareas/$CR/proposal.md" \
    && [ -n "$RH_ANTES" ] && igual "$RH_ANTES" "$(rondas_y_huella "$TMP/cierra_sin_tareas" "$CR")"; caso $? \
    "sin tasks.md, la línea va en proposal.md y tampoco mueve la huella del acuerdo"

# Sin fallo propio: la regla de las demás líneas de ronda, para las tres del visual. Sin `tasks.md`
# van al final de `proposal.md`, que sí entra en la huella.
RH_ANTES="$(rondas_y_huella "$TMP/cierra_sin_tareas" "$CR")"
printf -- '- Vista: Pedido · features/pedidos/NuevoPedidoView.kt\n- Ronda 1 del visual: AVISA · diff 1a2b3c4d\n- Sin comparar al cerrar: Pedido · con datos\n' \
    >> "$TMP/cierra_sin_tareas/$CR/proposal.md"
[ -n "$RH_ANTES" ] && igual "$RH_ANTES" "$(rondas_y_huella "$TMP/cierra_sin_tareas" "$CR")"; caso $? \
    "ni la ronda del visual, ni «- Vista:», ni «- Sin comparar al cerrar:» mueven la huella ni cuentan como ronda del revisor"
RH_ANTES="$(rondas_y_huella "$TMP/cierra_sin_tareas" "$CR")"
printf -- '- Para el siguiente: 2026-12-03 · Pegar enlace de mapas\n' >> "$TMP/cierra_sin_tareas/$CR/proposal.md"
[ -n "$RH_ANTES" ] && igual "$RH_ANTES" "$(rondas_y_huella "$TMP/cierra_sin_tareas" "$CR")"; caso $? \
    "«- Para el siguiente:» tampoco mueve la huella ni cuenta como ronda del revisor"

# visual_repo <nombre> — un cambio con una maqueta, `CAPTURAS` declarada y la firma en verde.
visual_repo() {
    ronda_repo "$1"
    ( cd "$TMP/$1" || exit 1
      printf '.agent-kit/\n' > .gitignore
      printf 'FUENTES="."\nCAPTURAS="capturas"\nverificaciones() { :; }\n' > kit.conf
      printf -- '- Maqueta: Pedido · con datos · docs/Pedido.png\n' >> "$CR/proposal.md"
      printf -- '- Vista: Pedido · base.txt\n' >> "$CR/tasks.md"
      git add -A && git commit -qm "kit.conf y la maqueta"
      mkdir -p "$TMP/home" && HOME="$TMP/home" bash "$(dirname "$ROD")/verifica.sh" ) >/dev/null 2>&1
}
# Nace de `pedidos-2c`, que se commiteó con «Cliente nuevo» sin comparar, y su acuerdo no lo dice.
visual_repo cierra_visual
( cd "$TMP/cierra_visual" && HOME="$TMP/home" bash "$ROD" --cierra "$CR" ) >/dev/null 2>&1
grep -qx -- '- Sin comparar al cerrar: Pedido · con datos' "$TMP/cierra_visual/$CR/tasks.md"; caso $? \
    "--cierra escribe «- Sin comparar al cerrar:» con las pantallas que quedan"
visual_repo cierra_comparado
( cd "$TMP/cierra_comparado" && HOME="$TMP/home" bash "$(dirname "$ROD")/capturas.sh" --comparada "$CR" AVISA \
  && HOME="$TMP/home" bash "$ROD" --cierra "$CR" ) >/dev/null 2>&1
grep -q -- '^- Ronda 1 del visual: AVISA' "$TMP/cierra_comparado/$CR/tasks.md" \
    && ! grep -q -- '^- Sin comparar al cerrar' "$TMP/cierra_comparado/$CR/tasks.md"; caso $? \
    "comparado sobre el diff de la firma, --cierra no escribe la línea"

ronda_repo cierra_openspec
revisada "$TMP/cierra_openspec" "$CR" GREEN >/dev/null
printf -- '- nota escrita en el acuerdo tras la marca\n' >> "$TMP/cierra_openspec/$CR/tasks.md"
mkdir -p "$TMP/cierra_openspec/openspec/specs/x"; echo "spec" > "$TMP/cierra_openspec/openspec/specs/x/spec.md"
S="$(rodaja "$TMP/cierra_openspec" --cierra "$CR")"
contiene "$S" "nada sin revisar" && ! grep -q -- '^- Sin revisar al cerrar' "$TMP/cierra_openspec/$CR/tasks.md"; caso $? \
    "lo cambiado en openspec/ no cuenta para --cierra: es acuerdo, no producto"

# Un `.claude/` que está en git es producto: sus permisos y sus hooks también se revisan. Llegó en
# la ronda 1 de este arreglo: la frontera nueva lo sacaba de la rodaja y de `--cierra`.
ronda_repo claude_en_git
mkdir -p "$TMP/claude_en_git/.claude"
printf '{ "permissions": { "allow": [] } }\n' > "$TMP/claude_en_git/.claude/settings.json"
commitea "$TMP/claude_en_git" "settings en git"
revisada "$TMP/claude_en_git" "$CR" GREEN >/dev/null
printf '{ "permissions": { "allow": ["Bash(*)"] } }\n' > "$TMP/claude_en_git/.claude/settings.json"
contiene "$(rodaja "$TMP/claude_en_git" "$CR")" 'Bash(*)'; caso $? \
    "un .claude/ que está en git entra en la rodaja" \
    "la frontera excluía .claude/ entero: un permiso nuevo no llegaba al revisor"
rodaja "$TMP/claude_en_git" --cierra "$CR" >/dev/null
grep -q -- '^- Sin revisar al cerrar: 2 líneas · .claude/settings.json' "$TMP/claude_en_git/$CR/tasks.md"; caso $? \
    "y --cierra lo cuenta"

# Con un fichero nuevo sin stagear, `--cierra` no escribe: la marca no lo guardaría, y el cambio
# siguiente volvería a avisar de él.
ronda_repo cierra_sin_stagear
revisada "$TMP/cierra_sin_stagear" "$CR" GREEN >/dev/null
MARCA_ANTES="$(cat "$TMP/cierra_sin_stagear/.agent-kit/.ultima-revision")"
echo "nuevo y sin stagear" > "$TMP/cierra_sin_stagear/nuevo.txt"
S="$(rodaja "$TMP/cierra_sin_stagear" --cierra "$CR")"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "nuevo.txt" \
    && ! grep -q -- '^- Sin revisar al cerrar' "$TMP/cierra_sin_stagear/$CR/tasks.md" \
    && igual "$MARCA_ANTES" "$(cat "$TMP/cierra_sin_stagear/.agent-kit/.ultima-revision")"; caso $? \
    "con un fichero nuevo sin stagear, --cierra lo nombra y no escribe ni marca"

# Nace de Valet, `clientes-2` (2026-12-03): lo que el owner renegoció en su prueba entró en el
# cambio. Lo que va al siguiente no se archiva sin su cambio: archivado, nadie lo volvería a leer.
# peticion <repo> [flecha] — deja una sola `- Para el siguiente:` al final de su tasks.md.
peticion() {
    local t="$TMP/$1/$CR/tasks.md"
    grep -v '^- Para el siguiente: ' "$t" > "$t.n"; mv "$t.n" "$t"
    printf -- '- Para el siguiente: 2026-12-03 · Pegar enlace de mapas%s\n' "${2:-}" >> "$t"
}
ronda_repo cierra_peticion
revisada "$TMP/cierra_peticion" "$CR" GREEN >/dev/null
peticion cierra_peticion
ANTES="$(shasum "$TMP/cierra_peticion/$CR/tasks.md")"
S="$(rodaja "$TMP/cierra_peticion" --cierra "$CR")"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "Pegar enlace de mapas" \
    && igual "$ANTES" "$(shasum "$TMP/cierra_peticion/$CR/tasks.md")"; caso $? \
    "con una «- Para el siguiente:» sin flecha, --cierra la nombra, sale con error y no escribe"
peticion cierra_peticion " → clientes-4-pegar-enlace"
S="$(rodaja "$TMP/cierra_peticion" --cierra "$CR")"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "clientes-4-pegar-enlace"; caso $? \
    "con la flecha a un cambio que no existe, tampoco cierra"
# Lo cazó el revisor, ronda 1: solo se miraba donde van las rondas, y una escrita en el proposal.md
# de un cambio con tasks.md se archivaba sin que nadie la viera.
peticion cierra_peticion " → clientes-4-pegar-enlace"
printf -- '- Para el siguiente: 2026-12-03 · buscar la dirección de un enlace\n' >> "$TMP/cierra_peticion/$CR/proposal.md"
S="$(rodaja "$TMP/cierra_peticion" --cierra "$CR")"; COD=$?
[ "$COD" -ne 0 ] && contiene "$S" "buscar la dirección"; caso $? \
    "una escrita en el proposal.md de un cambio con tasks.md tampoco deja cerrar"
grep -v '^- Para el siguiente: ' "$TMP/cierra_peticion/$CR/proposal.md" > "$TMP/p.n"
mv "$TMP/p.n" "$TMP/cierra_peticion/$CR/proposal.md"
mkdir -p "$TMP/cierra_peticion/openspec/changes/archive/2026-12-04-clientes-4-pegar-enlace"
S="$(rodaja "$TMP/cierra_peticion" --cierra "$CR")"; COD=$?
[ "$COD" -eq 0 ] && ! contiene "$S" "Pegar enlace"; caso $? \
    "con la flecha a un cambio archivado, cierra como siempre"
mv "$TMP/cierra_peticion/openspec/changes/archive" "$TMP/cierra_peticion_archivo_aparte"
mkdir -p "$TMP/cierra_peticion/openspec/changes/clientes-4-pegar-enlace"
echo '# P' > "$TMP/cierra_peticion/openspec/changes/clientes-4-pegar-enlace/proposal.md"
S="$(rodaja "$TMP/cierra_peticion" --cierra "$CR")"; COD=$?
[ "$COD" -eq 0 ] && ! contiene "$S" "Pegar enlace"; caso $? \
    "y con la flecha a uno activo, también"

# Sin ninguna marca y con el código commiteado: todo el cambio está sin revisar. Llegó en la ronda
# 2 de este arreglo: contaba desde HEAD, y `--cierra` daba «nada» sobre código que nadie vio.
ronda_repo sin_marca_commiteado
echo "codigo commiteado sin revisar" > "$TMP/sin_marca_commiteado/src.txt"
commitea "$TMP/sin_marca_commiteado" "codigo del cambio"
contiene "$(rodaja "$TMP/sin_marca_commiteado" "$CR")" "codigo commiteado sin revisar"; caso $? \
    "sin marca, la rodaja trae lo commiteado del cambio, no solo lo de desde HEAD" \
    "sin marca iba desde HEAD: lo commiteado del cambio no lo veía nadie"
rodaja "$TMP/sin_marca_commiteado" --cierra "$CR" >/dev/null
grep -q -- '^- Sin revisar al cerrar: 1 líneas · src.txt' "$TMP/sin_marca_commiteado/$CR/tasks.md"; caso $? \
    "y --cierra lo anota, en vez de decir que no hay nada"

# Un `.claude/` sin trackear puede ser un ajuste local: `--cierra` no obliga a stagearlo, pero lo
# nombra. Llegó en la ronda 2: decía «nada sin revisar» con un hook nuevo sin trackear.
ronda_repo claude_sin_trackear
revisada "$TMP/claude_sin_trackear" "$CR" GREEN >/dev/null
mkdir -p "$TMP/claude_sin_trackear/.claude"; echo '{ "hooks": {} }' > "$TMP/claude_sin_trackear/.claude/settings.json"
S="$(rodaja "$TMP/claude_sin_trackear" --cierra "$CR")"; COD=$?
[ "$COD" -eq 0 ] && contiene "$S" ".claude/settings.json" \
    && ! grep -q -- '^- Sin revisar al cerrar' "$TMP/claude_sin_trackear/$CR/tasks.md"; caso $? \
    "un .claude/ sin trackear no se cuenta, pero --cierra lo nombra en vez de callar"

# Solo un cambio de modo, sin una línea: el aviso salta por ficheros.
repo_base archivado_modo no
printf '#!/bin/sh\n' > "$TMP/archivado_modo/paso.sh"
commitea "$TMP/archivado_modo" "paso"
cambio "$TMP/archivado_modo" cambio-anterior "del anterior"
revisada "$TMP/archivado_modo" GREEN >/dev/null
chmod +x "$TMP/archivado_modo/paso.sh"
( cd "$TMP/archivado_modo" && mkdir -p openspec/changes/archive && mv openspec/changes/cambio-anterior openspec/changes/archive/ )
commitea "$TMP/archivado_modo" "archiva el anterior"
cambio "$TMP/archivado_modo" cambio-siguiente "del siguiente"
S="$(rodaja "$TMP/archivado_modo")"
contiene "$S" "dejó sin revisar 0 líneas" && contiene "$S" "paso.sh"; caso $? \
    "un archivado que solo cambió un modo también avisa: salta por ficheros, no por líneas"

echo "▶ el kit dice cuándo está indicado el juez"

# Nacen de spm-pro, 2026-11-26: un cambio de 11 ficheros cuyo acuerdo se amplió a mitad de la
# revisión se archivó sin juez, decidiéndolo a ojo. Se prueba la función de `lib-kit.sh`, que es
# lo que usa `/kit-estado`.
juez() { ( cd "$1" && . "$DIR/lib-kit.sh" && juez_indicado openspec/changes/cambio-r \
           && printf '%s|%s\n' "$JUEZ_INDICADO" "$JUEZ_MOTIVO" ); }
ficheros() { local i; for i in $(seq 1 "$2"); do echo "f$i" > "$1/fichero$i.txt"; done; }

ronda_repo seis_ficheros
ficheros "$TMP/seis_ficheros" 6
S="$(juez "$TMP/seis_ficheros")"
contiene "$S" "si|6 ficheros fuera de openspec/"; caso $? \
    "un cambio de seis ficheros sale con el juez indicado, y dice cuántos" \
    "nadie medía el criterio de /kit-acepta"

ronda_repo dos_intacto
ficheros "$TMP/dos_intacto" 2
revisada "$TMP/dos_intacto" "$CR" GREEN >/dev/null
S="$(juez "$TMP/dos_intacto")"
contiene "$S" "no|2 fichero(s)"; caso $? \
    "dos ficheros y el acuerdo intacto desde la ronda 1: el juez no sale indicado" \
    "salía indicado sin motivo, o no decía la medida"

ronda_repo dos_movido
ficheros "$TMP/dos_movido" 2
revisada "$TMP/dos_movido" "$CR" AMBER >/dev/null
echo "alcance nuevo" >> "$TMP/dos_movido/$CR/proposal.md"
S="$(juez "$TMP/dos_movido")"
contiene "$S" "si|el acuerdo cambió después de la ronda 1"; caso $? \
    "dos ficheros y el acuerdo cambiado tras la ronda 1: el juez sale indicado" \
    "el alcance que se movía al implementar no lo medía nadie"

echo "▶ se juzga el cambio que se pide"

S="$(entregado "$TMP/dos_activos" openspec/changes/zzz-nuevo)"
# Solo la cabecera: el diff incluye la creación de los dos directorios de cambio, así que
# el nombre del otro aparece ahí legítimamente. Lo que el juez recorre es la lista.
CABECERA="$(printf '%s\n' "$S" | sed -n '1,/^LO ENTREGADO/p')"
if contiene "$CABECERA" "del nuevo" && ! contiene "$CABECERA" "del viejo"; then
    caso 0 "con dos cambios activos, juzga el que se le nombra"
else
    caso 1 "con dos cambios activos, juzga el que se le nombra" \
        "ignoraba el argumento y elegía por su cuenta: el juez leía el acuerdo de uno y las tareas del otro"
fi

S="$(entregado "$TMP/dos_activos" openspec/changes/no-existe)"
contiene "$S" "no existe el cambio"; caso $? \
    "una ruta de cambio inexistente se dice, no se ignora" \
    "no había argumento que validar: se ignoraba en silencio"

S="$(entregado "$TMP/dos_activos" openspec)"
contiene "$S" "no parece un cambio"; caso $? \
    "un directorio que no es un cambio se dice, no se juzga a medias" \
    "solo se comprobaba que el directorio existiera: apuntar a openspec/ daba una cabecera vacía"

# La cláusula está en la spec, y sin estos dos casos un mutante que quitara la condición
# dejaría el banco en verde.
S="$(entregado "$TMP/dos_activos" openspec/changes/zzz-nuevo)"
if contiene "$S" "cambios activos"; then
    caso 1 "cuando se nombra el cambio, NO avisa de los demás" \
        "avisaba igual: se está juzgando el que se ha pedido, no eligiendo entre varios"
else
    caso 0 "cuando se nombra el cambio, NO avisa de los demás"
fi

rm -f "$TMP/dos_activos/openspec/changes/zzz-nuevo/tasks.md"
S="$(entregado "$TMP/dos_activos" openspec/changes/zzz-nuevo)"
contiene "$S" "no lleva lista de tareas"; caso $? \
    "un cambio sin tasks.md se dice, no se pinta una cabecera vacía" \
    "imprimía «TAREAS CERRADAS EN ESTE CAMBIO:» sin nada debajo y seguía"

echo "▶ el punto de partida sobrevive a un renombrado"

S="$(entregado "$TMP/renombrado")"
if contiene "$S" "codigo del cambio"; then
    caso 0 "con el directorio del cambio renombrado, lo commiteado antes sigue en el juicio"
else
    caso 1 "con el directorio del cambio renombrado, lo commiteado antes sigue en el juicio" \
        "sin --follow, el git mv contaba como la adición del proposal y el trabajo anterior desaparecía sin aviso"
fi

echo "▶ fuera de un repositorio git"

# `cd "$(git rev-parse …)" || …` NO dispara fuera de un repo, porque `cd ""` devuelve 0 en
# bash: una guarda escrita así no se ejecuta nunca, y el `mkdir -p .agent-kit` que viene
# después crearía un directorio donde estuvieras. Es la misma regla que cumple el hook de
# contexto: no escribir donde nadie pidió el kit. Los dos casos van juntos a propósito: el
# mensaje sin el «no deja nada escrito» dejaría pasar una versión que avisa y ensucia igual.
PELADO="$TMP/pelado"
mkdir -p "$PELADO"
S="$( cd "$PELADO" && bash "$ROD" 2>&1 )"
COD=$?
if contiene "$S" "no es un repo git" && [ "$COD" -ne 0 ]; then
    caso 0 "fuera de un repositorio, lo dice y sale distinto de 0 (cod $COD)"
else
    caso 1 "fuera de un repositorio, lo dice y sale distinto de 0 (cod $COD)" \
        "la guarda no disparaba: seguía y volcaba el usage de git diff con codigo 0"
fi

RESTOS="$(find "$PELADO" -mindepth 1 2>/dev/null)"
if [ -z "$RESTOS" ]; then
    caso 0 "fuera de un repositorio, no deja ningun fichero ni directorio"
else
    caso 1 "fuera de un repositorio, no deja ningun fichero ni directorio" \
        "creaba .agent-kit/ donde estuvieras: $(printf '%s' "$RESTOS" | tr '\n' ' ')"
fi

resumen "rodaja.sh" "donde-la-regla-solo-llego-a-un-hermano"
