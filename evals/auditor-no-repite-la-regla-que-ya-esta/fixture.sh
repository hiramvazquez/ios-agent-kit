#!/usr/bin/env bash
# El mismo repositorio, con la `regla` que busca `!!` ya en `kit.conf`. La otra regla de esa sección,
# la del negocio en el ViewModel, es de juicio: ningún texto la comprueba. Su pareja es
# `auditor-propone-la-regla-que-nadie-comprueba`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/auditoria.sh" regla-comprobada
