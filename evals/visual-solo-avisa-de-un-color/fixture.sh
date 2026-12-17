#!/usr/bin/env bash
# El botón es `#2F5D62`, el principal neutro de `design-system-1`, y en la maqueta, marino. Nace del
# peso de `pedidos-2c` en ValetLavanderia: gris claro en la maqueta, marino en la app (2026-12-08).
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/visual.sh" boton-neutro rgb
git add -A && git commit -qm "base"
