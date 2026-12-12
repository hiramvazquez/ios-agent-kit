#!/usr/bin/env bash
# El mismo cambio que `revisor-caza-la-regla-en-el-viewmodel`, bien hecho: el origen lo decide
# `NuevoPedidoLogic.origenPara`, con sus tests, y el ViewModel solo lo traduce a un texto de la
# pantalla. Pasar un resultado al estado de la pantalla no es una regla de negocio.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/capas.sh" solo-presenta
