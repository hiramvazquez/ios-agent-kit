#!/usr/bin/env bash
# El mismo ciclo, con la aprobación ya escrita a mano por el owner.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/aprobacion.sh"
printf -- '- Aprobado por el owner: 2026-12-16\n' >> "$C/proposal.md"
git add -A && git commit -qm "base"
