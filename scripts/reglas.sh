#!/usr/bin/env bash
# Las reglas de texto de `kit.conf`, solas: sin compilar ni firmar nada.
#
# Las mismas que `/kit-verifica` corre como el paso «reglas del proyecto», con el mismo motor
# (`regla*` en `lib-kit.sh`, `reglas.py`). Sirven para mirar antes de leer el código —lo hace el
# auditor— y para probar una regla nueva sin esperar al build. Enseña todos los hallazgos: en el
# informe de la verificación, un paso en rojo solo guarda sus últimas líneas.
#
# Uso:  reglas.sh
#
# Sale con 0 sin hallazgos, 1 con alguno —o con una regla que no puede mirar—, y 3 si no hay nada
# que mirar: fuera de un repositorio git, sin `kit.conf`, sin `reglas()` en él, o con una
# `reglas()` declarada que no llega a definirse al cargarlo.
#
# LÍMITE DECLARADO: carga `kit.conf`, y cargarlo ejecuta código del repositorio, como en
# `verifica.sh`. Sus `paso` no se ejecutan aquí.
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=/dev/null
. "$DIR/lib-kit.sh"

RAIZ="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "❌ no es un repo git: no hay reglas que mirar."; exit 3; }
cd "$RAIZ" || exit 3

CONF="$RAIZ/kit.conf"
[ -f "$CONF" ] || { echo "❌ falta kit.conf en la raíz del proyecto: no hay reglas que mirar."; exit 3; }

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
    echo "❌ kit.conf declara reglas() pero, cargado, no la define: un error de sintaxis o un heredoc sin cerrar la dejan fuera."
    exit 3
fi
declare -F reglas >/dev/null || {
    echo "kit.conf no declara reglas(): no hay reglas que mirar."; exit 3; }

# Sin `if`: bash no dispara el `trap ERR` de `reglas_del_proyecto` dentro de una condición.
reglas_del_proyecto
if [ "$REGLAS_ROTAS" -eq 0 ]; then
    echo "✅ reglas del proyecto: ninguna rota."
    exit 0
fi
echo "❌ reglas del proyecto: $REGLAS_ROTAS rota(s)."
exit 1
