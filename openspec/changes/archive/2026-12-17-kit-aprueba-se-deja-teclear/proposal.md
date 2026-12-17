# `/kit-aprueba` se deja teclear

Depende de: nada.

## Why

El owner fue a aprobar `pantallas-pulido-1` en ValetLavanderia y no pudo: «no me deja escribir al
final, cayendo siempre en el error» (2026-12-17, dos veces). Medido ese día con Claude Code 2.1.352
en un pseudoterminal, hay dos formas naturales de teclearlo y fallan las dos:

- **Intro sobre la sugerencia del menú** lanza el comando al instante, sin argumentos. El script se
  niega con un 1, y un `!` que sale distinto de 0 aborta el comando entero: la guía llega como
  «Shell command failed for pattern …».
- **Teclear `/kit-aprueba <cambio>`**, que es lo que el propio mensaje manda, da «Unknown command».
  Con argumentos, Claude Code solo reconoce un comando de plugin por su nombre entero.

Solo funciona `/ios-agent-kit:kit-aprueba <cambio>`, y el kit no lo dice en ningún sitio.

## What Changes

- **Una negativa de `/kit-aprueba` se lee como su salida**, no como un comando roto: la línea del
  comando tolera el código de salida. `aprueba.sh` sigue saliendo con 1 en una terminal.
- **Los que esperan aprobación salen con su comando listo para copiar**, uno por línea, y el mensaje
  dice que en el menú es Tab, y no Intro, lo que deja escribir el cambio detrás.
- **Donde el kit manda al owner teclearlo, da el nombre entero**: la salida de `aprueba.sh`, el
  motivo del hook, `/kit-ciclo`, `docs/FLUJO.md` y `docs/PIEZAS.md`.

## Fuera de alcance

- Aprobar sin nombrar el cambio, aunque solo espere uno. Esa salvaguarda viene de un fallo real
  («escribelo tu y continua», `sexta-1`) y quitarla es otra decisión del owner.
- Cambiar lo que hace Intro en el menú: es de Claude Code, y no hay campo documentado para ello.
- Los textos que nombran `/kit-telefono` con un cambio. `docs/PIEZAS.md` dice la regla para todos.
- La marca `· /kit-aprueba` de la línea y la de la bitácora: las lee el kit y no se teclean.
- Repetir los dos evals de la aprobación, que cuestan dinero. Sus graders cambian con el nombre.

## Criterios de aceptación

- [ ] Con el comando cargado sin argumentos, Claude Code enseña la lista y no «Shell command failed».
- [ ] `aprueba.sh` sin argumentos, o con un nombre que falla, sigue sin escribir nada y sale con 1.
- [ ] Cada cambio que espera sale con `/ios-agent-kit:kit-aprueba <cambio>`.
- [ ] El motivo del hook y `/kit-ciclo` dan el nombre entero.

## Impact

`commands/kit-aprueba.md`, `commands/kit-ciclo.md`, `scripts/aprueba.sh`,
`scripts/verifica-ciclo.sh`, `docs/FLUJO.md`, `docs/PIEZAS.md` y dos graders de `evals/`.

- Tipo: transversal
- Pedido por el owner el 2026-12-17: «arregla kit-aprueba que no me deja escribir al final, cayendo
  siempre en el error».
- Corrección del acuerdo (2026-12-17, ronda 1 del revisor y del juez): el delta conservaba un
  escenario en el que el owner teclea `/kit-aprueba pedidos-2d` y la línea se escribe, que es lo
  que este cambio mide como roto. Ese y los dos de «Solo el owner invoca `/kit-aprueba`», que el
  delta no traía, dan ahora el nombre entero. Lo entregado no cambia.
- Decisión del owner (2026-12-17): da por buena esa corrección, sin otra ronda del juez, y pide
  publicar la 2.9.1.
- **Revisor**: una ronda, por `openspec/config.yaml`. **Juez**: sí, porque toca `scripts/`.
