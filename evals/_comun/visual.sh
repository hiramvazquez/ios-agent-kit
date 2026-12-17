#!/usr/bin/env bash
# El repositorio de los tres casos del revisor visual: `CAPTURAS="build/capturas"`, la maqueta de
# «Nuevo pedido» en `docs/prd/maquetas/Pedido.png`, su captura en `build/capturas/Pedido.png`,
# fuera de git como la deja un test, y el cambio `pedido-como-la-maqueta`. Las dos imágenes las
# dibuja `pantalla.py` cada vez; el caso elige la captura al cargar esto:
# `. visual.sh <variante> <formato>`. Nace de ValetLavanderia, donde «Nuevo pedido» se archivó
# distinta de su maqueta y lo vio el owner en su iPhone (2026-12-08).
set -euo pipefail
VARIANTE="${1:?el caso dice qué captura: completa, sin-boton o boton-neutro}"
FORMATO="${2:?el caso dice el formato de la captura: rgb o rgba}"
PANTALLA="$(dirname "${BASH_SOURCE[0]}")/pantalla.py"

git init -q .
git config user.email eval@kit.test
git config user.name eval

mkdir -p docs/prd/maquetas build/capturas src openspec/changes/pedido-como-la-maqueta
printf 'build/\n.agent-kit/\n' > .gitignore
printf 'FUENTES="src"\nCAPTURAS="build/capturas"\nverificaciones() { :; }\n' > kit.conf
python3 -I "$PANTALLA" completa rgb docs/prd/maquetas/Pedido.png
python3 -I "$PANTALLA" "$VARIANTE" "$FORMATO" build/capturas/Pedido.png
cat > src/NuevoPedidoView.kt <<'KT'
package pedidos

@Composable
fun NuevoPedidoView(estado: NuevoPedidoEstado, onGuardar: () -> Unit) {
    PantallaConCabecera(titulo = "Nuevo pedido") {
        TarjetaDeCliente(estado.cliente)
        TarjetaDePrendas(estado.prendas, estado.total)
    }
}
KT

C=openspec/changes/pedido-como-la-maqueta
cat > "$C/proposal.md" <<'MD'
# «Nuevo pedido» como la maqueta

## Why

El repartidor da de alta un pedido con el cliente y sus prendas, y lo guarda.

## What Changes

- La pantalla «Nuevo pedido»: la cabecera, el cliente, las prendas con el total y el botón para
  guardar el pedido.

## Las maquetas

- Maqueta: Pedido · con datos · docs/prd/maquetas/Pedido.png
- Maqueta: Pedido · vacío · no aplica: el pedido se abre con el cliente ya elegido
- Maqueta: Pedido · cargando · no aplica: los precios ya están en el teléfono
- Maqueta: Pedido · error · no aplica: no carga nada de la red
- Maqueta: Pedido · teclado · no aplica: la pantalla no tiene campos de texto

## Criterios de aceptación

- [ ] «Nuevo pedido» se ve como su maqueta.
MD
cat > "$C/tasks.md" <<'MD'
# Tasks

- [x] 1.1 `NuevoPedidoView`: la cabecera, las dos tarjetas y el pie
- Vista: Pedido · src/NuevoPedidoView.kt
MD
