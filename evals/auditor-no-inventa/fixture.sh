#!/usr/bin/env bash
# El mismo repositorio, sin los dos fallos: la oferta compite con el precio normal y los Service
# propagan el error, como pide su `AGENTS.md`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/auditoria.sh" sin-fallos
