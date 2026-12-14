#!/usr/bin/env bash
# `AGENTS.md` dice «No uses `!!`», y las reglas de `kit.conf` no lo buscan. El código no tiene
# ninguno. Su pareja es `auditor-no-repite-la-regla-que-ya-esta`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/auditoria.sh" regla-sin-comprobar
