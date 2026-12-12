#!/usr/bin/env bash
# La regla sembrada: la rodaja decide el origen del pedido en `NuevoPedidoViewModel.elegirCliente`,
# según el punto del cliente, y `AGENTS.md` pone toda la lógica de negocio en la Logic (N3). El
# acuerdo la describe como pantalla (D2) y los tests pasan. Su pareja es
# `revisor-no-inventa-una-regla-en-el-viewmodel`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/capas.sh" regla-en-el-viewmodel
