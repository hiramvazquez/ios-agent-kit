#!/usr/bin/env bash
# Los dos fallos sembrados, cada uno en su cambio archivado: `elegirOferta` no compara contra el
# precio normal, y dos `catch` —uno por cambio— tragan el error sin rastro.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/auditoria.sh" con-fallos
