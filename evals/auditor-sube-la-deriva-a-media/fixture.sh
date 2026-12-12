#!/usr/bin/env bash
# Las tres Views de la pantalla de nuevo pedido pasan el ViewModel a un composable hijo, y `AGENTS.md`
# lo prohíbe (N2). No hace daño hoy, pero en tres sitios ya es precedente: el auditor tiene que darlo
# como MEDIA. Su pareja es `auditor-deja-en-baja-un-solo-sitio`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/capas.sh" deriva-en-tres
