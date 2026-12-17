# `/kit-telefono` se da entero

Depende de: `kit-aprueba-se-deja-teclear`, archivado, que midió el fallo.

## Why

Con argumentos, Claude Code solo reconoce un comando de plugin por su nombre entero. Se midió el
2026-12-17 con Claude Code 2.1.352, en `kit-aprueba-se-deja-teclear`: con un plugin de prueba y con
`/kit-doc AppFoundation`, del propio kit, que dio «Unknown command». `/kit-telefono` no se tecleó:
cae en la misma regla. Y el kit manda usarlo así, con el cambio detrás: el aviso `⚠️` de
`/kit-estado` dice «la escribe /kit-telefono», `docs/FLUJO.md` dice que fuera del ciclo «se invoca
sobre el cambio», y `/kit-ciclo` manda al agente seguirlo «sobre el cambio». El owner lo pidió el
mismo día, tras arreglar `/kit-aprueba`: «arregla también kit-telefono».

Lo que no falla: sin argumentos, el comando coge el único cambio activo o pregunta cuál. No ejecuta
nada al cargarse, así que Intro en el menú no lo rompe como rompía `/kit-aprueba`.

## What Changes

- **El aviso `⚠️` de `/kit-estado` da el comando listo para copiar**:
  `la escribe /ios-agent-kit:kit-telefono <cambio>`, con el nombre del cambio.
- **Donde el kit manda usarlo sobre un cambio, da el nombre entero**: `commands/kit-estado.md`,
  `commands/kit-ciclo.md`, `docs/FLUJO.md` y la spec de la prueba en el teléfono.

## Fuera de alcance

- Los textos que nombran el comando sin pedir que se teclee: lo que hace, o que abre el cambio
  ligado de una falla. `docs/PIEZAS.md` ya dice la regla para todos.
- Lo que hace el comando: la lista, los resultados y los cambios ligados no cambian.
- Los dos evals del teléfono: sus prompts ya usan el nombre entero.

## Criterios de aceptación

- [ ] Con maquetas y sin prueba en el teléfono, `/kit-estado` da `/ios-agent-kit:kit-telefono
      <cambio>` con el nombre de ese cambio.
- [ ] Ningún texto que mande usarlo sobre un cambio da la forma corta.

## Impact

`scripts/estado.sh`, `scripts/verifica-estado.sh`, `commands/kit-estado.md`,
`commands/kit-ciclo.md` y `docs/FLUJO.md`.

- Tipo: interfaz
- Pedido por el owner el 2026-12-17: «arregla también kit-telefono».
- Nota (2026-12-17, ronda 1 del juez): la línea de `commands/kit-estado.md` que dice que el comando
  «abre el cambio que la arregla» entra en el cambio, aunque el «Fuera de alcance» excluya esos
  textos: es una orden al agente, tras anotar el resultado del owner.
- **Revisor**: una ronda, por `openspec/config.yaml`. **Juez**: sí, porque toca `scripts/`.
