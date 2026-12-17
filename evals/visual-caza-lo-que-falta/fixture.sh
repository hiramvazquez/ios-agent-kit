#!/usr/bin/env bash
# La captura no tiene el botón «GUARDAR PEDIDO». Nace del pie de `pedidos-2c` en ValetLavanderia,
# una tarjeta suelta donde la maqueta tiene una barra a todo el ancho (2026-12-08).
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/visual.sh" sin-boton rgb
git add -A && git commit -qm "base"
