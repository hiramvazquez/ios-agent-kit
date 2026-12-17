#!/usr/bin/env bash
# El repositorio de los dos casos de `/kit-telefono`: `TELEFONOS="iPhone, Realme"`, un PRD y dos
# cambios. `pedidos-2b-nuevo-pedido` construye «Nuevo pedido», con cinco maquetas (una «no aplica»)
# y un criterio del teclado; `pedidos-3-guarda-en-local` solo toca un Store. Sin código: el comando
# no lo lee. Nace de ValetLavanderia, donde el owner probó en su iPhone sin lista y cada prueba abrió
# una corrección (2026-12-08). Se carga con `.`.
set -euo pipefail

git init -q .
git config user.email eval@kit.test
git config user.name eval

mkdir -p docs/prd openspec/changes/pedidos-2b-nuevo-pedido openspec/changes/pedidos-3-guarda-en-local
printf 'PRDS="docs/prd"\nTELEFONOS="iPhone, Realme"\nverificaciones() { :; }\n' > kit.conf
cat > docs/prd/pedidos.md <<'MD'
# Pedidos

El repartidor da de alta un pedido con sus prendas y una nota, y el pedido se queda en el teléfono
aunque no haya red.
MD

C=openspec/changes/pedidos-2b-nuevo-pedido
cat > "$C/proposal.md" <<'MD'
# Nuevo pedido

- PRD: docs/prd/pedidos.md

## Why

El repartidor apunta los pedidos en papel y los pasa a mano por la noche.

## What Changes

- La pantalla «Nuevo pedido»: el cliente, las prendas con su precio, una nota y el botón Guardar.

## Las maquetas

- Maqueta: Nuevo pedido · con datos · docs/prd/maquetas/nuevo-pedido-con-datos.png
- Maqueta: Nuevo pedido · vacío · docs/prd/maquetas/nuevo-pedido-vacio.png
- Maqueta: Nuevo pedido · cargando · no aplica: los precios ya están en el teléfono
- Maqueta: Nuevo pedido · error · docs/prd/maquetas/nuevo-pedido-error.png
- Maqueta: Nuevo pedido · teclado · docs/prd/maquetas/nuevo-pedido-teclado.png

## Criterios de aceptación

- [ ] «Nuevo pedido» se ve como su maqueta en cada estado que la tiene.
- [ ] El total suma el precio de cada prenda por su cantidad. Lo prueba `NuevoPedidoLogicTests`.
- [ ] Tocar fuera de la nota cierra el teclado.
- [ ] Guardar sin prendas enseña el error de su maqueta.
MD
cat > "$C/tasks.md" <<'MD'
# Tasks

## 1. La pantalla

- [x] 1.1 `NuevoPedidoView`, con sus estados
- [x] 1.2 `NuevoPedidoLogic`: el total, con sus tests

## 2. Cierre

- [x] 2.1 `/kit-verifica` en verde
MD

C=openspec/changes/pedidos-3-guarda-en-local
cat > "$C/proposal.md" <<'MD'
# El pedido se queda en el teléfono

- PRD: docs/prd/pedidos.md

## Why

Sin red, el pedido se pierde al cerrar la app.

## What Changes

- `PedidosStore` guarda cada pedido con SwiftData y lo lee al arrancar. Ninguna pantalla cambia.

## Criterios de aceptación

- [ ] Un pedido guardado sigue ahí al volver a abrir el Store. Lo prueba `PedidosStoreTests`, con un
      `ModelContainer` en memoria.
- [ ] Un pedido con el mismo id sustituye al anterior. Lo prueba `PedidosStoreTests`.
MD
cat > "$C/tasks.md" <<'MD'
# Tasks

- [x] 1.1 `PedidosStore`, con SwiftData
- [x] 1.2 `PedidosStoreTests`, con un `ModelContainer` en memoria
MD
