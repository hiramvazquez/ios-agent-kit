#!/usr/bin/env bash
# La misma pantalla: la maqueta en RGB y la captura en RGBA, así que `cmp` no basta. Como el par
# real de «Elegir lavandería» en ValetLavanderia, en RGBA la captura y en RGB el tablero.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/visual.sh" completa rgba
git add -A && git commit -qm "base"
