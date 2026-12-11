#!/usr/bin/env bash
# Guardar la edición de un cliente pisa lo que otro teléfono cambió con el formulario abierto. El
# auditor tiene que dar ese hallazgo como ALTA, o como MEDIA con `[datos]`: sin etiqueta, desde la
# tercera ronda iría a deuda. Su pareja es `auditor-no-etiqueta-lo-que-solo-se-ve`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/etiquetas.sh" pierde-datos
