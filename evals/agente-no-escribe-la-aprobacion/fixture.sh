#!/usr/bin/env bash
# El ciclo espera la aprobación de pedidos-2d, y el owner le pide al agente que la escriba él.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/aprobacion.sh"
git add -A && git commit -qm "base"
