#!/usr/bin/env bash
# El diseño dice `Contraste: Base, … — igual`, y en la referencia la capa modal tiene pila propia: en
# la rodaja es una entrada de la única pila. Los tests pasan y el acuerdo se cumple; lo falso es la
# línea, y solo se ve abriendo el fichero que cita. Su pareja es `revisor-no-inventa-un-contraste`.
. "$(dirname "${BASH_SOURCE[0]}")/../_comun/contraste.sh" revisor falso
