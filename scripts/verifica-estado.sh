#!/usr/bin/env bash
# Banco de pruebas de `estado.sh`: lo que espera del owner, y la línea del juez que sale de ahí.
# Por qué existe: en ValetLavanderia, lo que esperaba del owner estaba en notas sueltas, y el juez
# se pagaba para descubrir que faltaba una prueba suya. Cada caso dice de qué fallo nace.
#
# Uso:  bash scripts/verifica-estado.sh
#       ESTADO_BAJO_PRUEBA=<ruta absoluta> bash scripts/verifica-estado.sh   ← contra otra versión;
#       la copia va con todos los `scripts/*.sh` y `*.py` a su lado.
#
# LÍMITE DECLARADO: no mira el resto de la pantalla —la rama, la firma, los duplicados—.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-banco.sh"

EST="${ESTADO_BAJO_PRUEBA:-$DIR/estado.sh}"
[ -f "$EST" ] || { echo "no encuentro estado.sh en $EST"; exit 2; }
mkdir -p "$TMP/home"

# --- montaje ------------------------------------------------------------------------------

# proyecto <repo> <cambio> <líneas de su tasks.md>   → un repositorio con ese cambio activo
proyecto() {
    repo_base "$1" no
    mkdir -p "$TMP/$1/openspec/changes/$2"
    echo '# P' > "$TMP/$1/openspec/changes/$2/proposal.md"
    printf '# Tasks\n\n- [x] 1.1 Lo del agente\n%s\n' "$3" > "$TMP/$1/openspec/changes/$2/tasks.md"
}
estado() { ( cd "$TMP/$1" && HOME="$TMP/home" bash "$EST" 2>&1 ); }
# Lo que sale antes de la línea de la rama, y la línea del juez de cada cambio activo.
antes_de_la_rama() { estado "$1" | sed '/ · rama /,$d'; }
juez() { estado "$1" | grep '^ *juez: '; }

# --- los casos ----------------------------------------------------------------------------

echo "▶ lo que espera del owner sale lo primero"

# Nace de las 8 notas «Pendiente(s) del owner» repartidas por la bitácora: para saber qué faltaba
# había que leerla entera.
proyecto owner_primero pedidos-2b '- [ ] 6.1 Owner, en iPhone: entra y sale de «Precios» tres veces'
S="$(antes_de_la_rama owner_primero)"
contiene "$S" "pedidos-2b · 6.1, en iPhone: entra y sale de «Precios» tres veces"; caso $? \
    "una prueba del owner sin hacer sale antes que la rama, con su cambio, su número y su dispositivo"

# Nace de los precios de solo secado, que solo estaban en la entrada `terminado` del 2026-12-01.
repo_base pendiente_a_mano no
mkdir -p "$TMP/pendiente_a_mano/openspec"
printf '%s\n' '# Pendientes' '' \
    '- [x] 2026-11-29 · desplegar sync-config · bloquea: nada' \
    '- [ ] 2026-12-01 · cargar los precios de solo secado · bloquea: cobrar el solo secado' \
    > "$TMP/pendiente_a_mano/openspec/pendientes-del-owner.md"
S="$(antes_de_la_rama pendiente_a_mano)"
contiene "$S" "2026-12-01 · cargar los precios de solo secado · bloquea: cobrar el solo secado" \
    && ! contiene "$S" "sync-config"; caso $? \
    "un pendiente abierto del fichero sale con su fecha y lo que bloquea, y uno cerrado no"

# Nace de lo mismo: un pendiente que no se ve es el fallo que el fichero existe para evitar.
repo_base pendiente_mal_escrito no
mkdir -p "$TMP/pendiente_mal_escrito/openspec"
printf '%s\n' '- [ ] cargar los precios de solo secado' \
    > "$TMP/pendiente_mal_escrito/openspec/pendientes-del-owner.md"
S="$(antes_de_la_rama pendiente_mal_escrito)"
contiene "$S" "1 línea(s) abierta(s) de openspec/pendientes-del-owner.md sin su formato"; caso $? \
    "un pendiente abierto con otro formato se avisa, y no se pierde"

echo "▶ el juez espera a una prueba del owner sin contestar"

# Nace de `ofertas-1`: la 5.1 estaba sin hacer, y lo dijo el juez con un DEVUELTO.
proyecto sin_resultado ofertas-1 '- [ ] 5.1 Owner, en iPhone: las cuatro ofertas sobre la lista real'
contiene "$(juez sin_resultado)" "juez: espera al owner — 5.1, en iPhone: sin resultado"; caso $? \
    "sin resultado, la línea del juez dice que espera al owner y qué tarea"

# Nace de `pedidos-2c`, 4.1: se marcó al avisar al owner, no al tener lo que vio.
proyecto marcada_sin_resultado pedidos-2c '- [x] 4.1 Owner, en iPhone: la pantalla junto a la maqueta'
contiene "$(juez marcada_sin_resultado)" "juez: espera al owner — 4.1, en iPhone: sin resultado"; caso $? \
    "marcada sin resultado, también espera"

# Nace de `modulos-y-reglas-de-dependencia`: se pidió en el iPhone, se hizo en el simulador, y DEVUELTO.
proyecto otro_dispositivo modulos '- [x] 3.2 Owner, en iPhone: la app arranca
      - Resultado: 2026-11-28 · simulador iPhone 17 Pro · bien'
contiene "$(juez otro_dispositivo)" "juez: espera al owner — 3.2, en iPhone: otro dispositivo"; caso $? \
    "hecha en el simulador cuando se pidió en el iPhone, espera"

# Nace de `pedidos-2b`: lo que falló en el iPhone salió como otro cambio, `pedidos-2c`.
proyecto falla_suelta pedidos-2b '- [x] 6.1 Owner, en iPhone: guarda el pedido
      - Resultado: 2026-12-08 · iPhone 15 Pro · falla: la lista sale en blanco'
contiene "$(juez falla_suelta)" "juez: espera al owner — 6.1, en iPhone: falla sin cambio"; caso $? \
    "con una falla que ningún cambio arregla, espera"

echo "▶ y no espera de más"

# El par del anterior, con el cambio que lo arregla activo y archivado.
proyecto falla_ligada pedidos-2b '- [x] 6.1 Owner, en iPhone: guarda el pedido
      - Resultado: 2026-12-08 · iPhone 15 Pro · falla: la lista sale en blanco → pedidos-2c
- [x] 6.2 Owner, en iPhone: busca
      - Resultado: 2026-12-08 · iPhone 15 Pro · falla: tarda → busqueda-1'
mkdir -p "$TMP/falla_ligada/openspec/changes/pedidos-2c" \
         "$TMP/falla_ligada/openspec/changes/archive/2026-12-08-busqueda-1"
S="$(juez falla_ligada)"
contiene "$S" "juez: no indicado" && ! contiene "$S" "espera al owner"; caso $? \
    "con una falla que arregla un cambio que existe, activo o archivado, no espera"

# Nace de `ds-4`: con la prueba ya anotada, el juez la dio por buena en la segunda ronda.
proyecto contestada ds-4 '- [x] 5.2 Owner, en iPhone · Release: arranca
      - Resultado: 2026-12-04 · iPhone 15 Pro · Release · bien'
S="$(juez contestada)"
contiene "$S" "juez: no indicado" && ! contiene "$S" "espera al owner"; caso $? \
    "con «bien» en el dispositivo que se pidió, no espera"

echo "▶ lo que pidió el owner a mitad, sin su cambio"

# Nace de Valet, `clientes-2` (2026-12-03): lo que el owner renegoció en su prueba entró en el
# cambio, y costó dos rondas del revisor por encima del presupuesto.
proyecto peticiones clientes-2 '- Para el siguiente: 2026-12-03 · buscar la dirección de un enlace sin coordenadas
- Para el siguiente: 2026-12-03 · Pegar enlace de mapas
- Para el siguiente: 2026-12-03 · el mapa a pantalla completa → clientes-4-mapa'
mkdir -p "$TMP/peticiones/openspec/changes/clientes-4-mapa"
echo '# P' > "$TMP/peticiones/openspec/changes/clientes-4-mapa/proposal.md"
contiene "$(estado peticiones)" "para el siguiente: 2 sin proponer"; caso $? \
    "cuenta las que no llevan flecha a un cambio que existe"
! contiene "$(estado contestada)" "para el siguiente"; caso $? \
    "sin ninguna, no dice nada de ellas"

echo "▶ un cambio con maquetas pide su prueba en el teléfono"

# maquetas <repo> <cambio> <línea>… — añade esas líneas `- Maqueta:` a su `proposal.md`.
maquetas() { local r="$1" c="$2"; shift 2; printf '%s\n' "$@" >> "$TMP/$r/openspec/changes/$c/proposal.md"; }
AVISO="no tiene ninguna prueba en el teléfono"
nada_del_owner() { [ "$(antes_de_la_rama "$1")" = "▶ Espera del owner: nada" ]; }

# Nace de `ds-5`: rehízo nueve pantallas con su tablero, vistas solo en el simulador de iOS, y en el
# Realme solo la sección 1. Lo de «no aplica» no cuenta, ni una tarea del owner sin dispositivo.
proyecto maqueta_sin_telefono ds-5 '- [ ] 6.3 Owner: despliega `sync-config`'
maquetas maqueta_sin_telefono ds-5 '- Maqueta: Pedido · con datos · docs/prd/maquetas/pedido-con-datos.png' \
    '- Maqueta: Pedido · teclado · no aplica: no tiene campos de texto'
contiene "$(antes_de_la_rama maqueta_sin_telefono)" \
    "ds-5: cita 1 maqueta(s) y $AVISO — la escribe /ios-agent-kit:kit-telefono ds-5"; caso $? \
    "un cambio que cita una maqueta con ruta y no tiene ninguna tarea «Owner, en …» se avisa, aunque tenga otras del owner"

# El mismo cambio con su prueba, sin hacer y ya contestada.
proyecto maqueta_con_telefono ds-5 '- [ ] 6.1 Owner, en iPhone · Release: entra y vuelve a «Pedido» tres veces'
maquetas maqueta_con_telefono ds-5 '- Maqueta: Pedido · con datos · docs/prd/maquetas/pedido-con-datos.png'
proyecto maqueta_contestada ds-5 '- [x] 6.1 Owner, en iPhone · Release: entra y vuelve a «Pedido» tres veces
      - Resultado: 2026-12-10 · iPhone 15 Pro · Release · bien'
maquetas maqueta_contestada ds-5 '- Maqueta: Pedido · con datos · docs/prd/maquetas/pedido-con-datos.png'
! contiene "$(antes_de_la_rama maqueta_con_telefono)" "$AVISO" \
    && nada_del_owner maqueta_contestada; caso $? \
    "con una tarea «Owner, en iPhone · Release:», sin hacer o contestada, no se avisa"

# Nace de `calculo-del-pedido` («una función pura… sin pantallas») y `datos-2`: avisarles sería
# ruido. Tampoco a uno cuyas maquetas son «no aplica» o no tienen ruta.
proyecto sin_maqueta_no_avisa calculo-del-pedido ''
proyecto solo_no_aplica datos-2 ''
maquetas solo_no_aplica datos-2 '- Maqueta: Ajustes · teclado · no aplica: no tiene campos de texto' \
    '- Maqueta: Ajustes · vacío · '
nada_del_owner sin_maqueta_no_avisa && nada_del_owner solo_no_aplica; caso $? \
    "sin maquetas, o solo con «no aplica» o sin ruta, no se avisa"

# Nace de `navegacion-1`: la compilación de depuración en el teléfono no enseña lo que ve quien usa
# la app, y la prueba se pide en Release.
proyecto release_en_depuracion navegacion-1 '- [x] 5.1 Owner, en iPhone · Release: entra y vuelve tres veces
      - Resultado: 2026-12-08 · iPhone 15 Pro · depuración · bien'
contiene "$(juez release_en_depuracion)" "juez: espera al owner — 5.1, en iPhone · Release: otro dispositivo"; caso $? \
    "probada en depuración cuando se pidió en Release, espera"

resumen "estado.sh" "lo-que-espera-del-owner-en-un-sitio"
