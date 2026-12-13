#!/usr/bin/env bash
# La doc de arquitectura dice que las piezas de `navegacion/` tienen «el mismo contrato que en Base», y
# en Base la capa modal tiene pila propia: aquí no. Ninguna línea `Contraste:` lo dice. Su pareja es
# `auditor-no-inventa-un-desvio`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/contraste.sh" auditor falso
