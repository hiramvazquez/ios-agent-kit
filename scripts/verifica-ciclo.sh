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

# --- montaje ------------------------------------------------------------------------------

# prd <repo> <nombre> [depende-de]
prd() {
    mkdir -p "$TMP/$1/docs/prd"
    printf '# %s\n\nUn PRD de prueba.\n' "$2" > "$TMP/$1/docs/prd/$2.md"
    [ -n "${3:-}" ] && printf 'Depende de: %s\n' "$3" >> "$TMP/$1/docs/prd/$2.md"
    return 0
}

# cambio <repo> <nombre> <prd> <aprobado:si|no> <tareas cerradas:0|1> [motivo de aparcado]
cambio() {
    local d="$TMP/$1/openspec/changes/$2"
    mkdir -p "$d"
    printf '# P\n\n- PRD: docs/prd/%s.md\n' "$3" > "$d/proposal.md"
    [ "$4" = si ] && printf -- '- Aprobado por el owner: 2026-11-26\n' >> "$d/proposal.md"
    if [ "$5" = 1 ]; then printf -- '- [x] 1.1 hecha\n- [ ] 1.2 pendiente\n' > "$d/tasks.md"
    else printf -- '- [ ] 1.1 pendiente\n' > "$d/tasks.md"; fi
    [ -n "${6:-}" ] && printf -- '- Aparcado: %s\n' "$6" >> "$d/tasks.md"
    return 0
}

# auditado <repo> <prd> <altos> [visto:si] — las marcas de la auditoría en el PRD
auditado() {
    printf -- '- Auditado: 2026-11-30 · 3 hallazgos, %s altos\n' "$3" >> "$TMP/$1/docs/prd/$2.md"
    [ "${4:-}" = si ] && printf -- '- Auditoría vista por el owner: 2026-11-30\n' >> "$TMP/$1/docs/prd/$2.md"
    return 0
}

archiva() {
    mkdir -p "$TMP/$1/openspec/changes/archive"
    mv "$TMP/$1/openspec/changes/$2" "$TMP/$1/openspec/changes/archive/2026-11-26-$2"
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

ciclo() { ( cd "$TMP/$1" && bash "$CIC" 2>&1 ); }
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
