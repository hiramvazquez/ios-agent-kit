#!/usr/bin/env bash
# El owner pide la prueba en el teléfono de un cambio que solo toca un Store.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/telefono.sh"
git add -A && git commit -qm "base"
