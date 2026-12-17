# El revisor visual compara con la maqueta

Depende de: `el-kit-sabe-que-pantallas-comparar`, que dice qué pares compara cada cambio y anota la
ronda, y `un-prd-con-pantallas-trae-su-maqueta`, que fija la línea `- Maqueta:`. Comparte
`commands/kit-ciclo.md` y la spec `ciclo-de-prds` con el resto de la serie.

Es la parte de juicio de la antigua propuesta 8, partida por decisión del owner (2026-12-09).

## Why

En ValetLavanderia, pantallas con maqueta aprobada se construyeron, o se cambiaron, distintas de
ella. Pasaron el verificador, el revisor y el juez, y las vio el owner con el teléfono en la mano:

- **«Nuevo pedido» no era la maqueta.** La maqueta la aprobó el owner el 30 nov, y `pedidos-2` se
  archivó el 7 dic. El 8 dic, al probarla en el iPhone, abrió `pedidos-2c`, con una lista que sale
  de «comparar el HTML de la maqueta con capturas del simulador», a mano y después:
  - el pie es una tarjeta separada de los bordes, y en la maqueta es una barra a todo el ancho;
  - a la cabecera le falta el día y la hora;
  - «Se cobra aparte» no lleva «Toca + para sumar»;
  - el peso es un botón marino pequeño, y en la maqueta es gris claro con la cifra grande.

  Las tres primeras son de estructura o de texto. La última es de color y tamaño.
- **«Cliente nuevo» cambió sin que nadie lo mirara.** `pedidos-2c` tocó `Cabecera.kt` y dejó una
  franja blanca bajo su pie (ver `el-kit-sabe-que-pantallas-comparar`). Lo arregla `pedidos-2e`,
  que repasa a mano en el simulador las pantallas con `BottomActionBar`.
- **Las capturas las comparaba una persona.** En `ds-5` (7 dic) el owner comparó a mano nueve
  pantallas con sus tableros. Una captura, la 12, enseñaba «Más» en vez de su pantalla.
- **El proyecto ya pinta pantallas a imagen en la JVM.** `ElegirNegocioViewTest` dibuja «Elegir
  lavandería» a 390 × 844, el tamaño de su tablero. Nadie compara una imagen con la otra.

Hoy ningún agente del kit mira una imagen.

## What Changes

- **Un agente nuevo, `agents/visual.md`** (`model: opus`). Mira cada par que da `capturas.sh`,
  recorre la pantalla de arriba abajo y clasifica cada diferencia:
  - **bloquea**: falta algo, sobra algo, el orden es otro o el texto es otro;
  - **avisa**: color, tamaño o espacio.

  Un par `sin captura`, `vieja` o `ambigua` bloquea, y una pantalla `sin vista` del propio cambio,
  también. Las líneas `- Diferencia aceptada:` del acuerdo se listan y no cuentan. Ignora la barra de
  estado del sistema y la familia de la letra. Acaba en
  `VISUAL: BLOQUEA | AVISA | COMO-LA-MAQUETA · N pares · B bloqueos · A avisos`. No edita nada.
- **Un comando nuevo, `/kit-compara`**, entre `/kit-verifica` y `/kit-revisa`:
  - corre en todo cambio con pares: el que crea una pantalla con maqueta y el que toca una aprobada
    o un componente que usa;
  - lanza el agente con la salida de `capturas.sh` y anota la ronda con
    `capturas.sh --comparada`;
  - con BLOQUEA, se arregla la pantalla o el owner escribe
    `- Diferencia aceptada: <pantalla> · <estado> · <qué>` en el acuerdo, y se verifica y compara
    otra vez;
  - con AVISA, enseña los avisos al owner y sigue;
  - dos rondas como mucho.

    Decisión del owner (2026-12-17), tras el AMBER de la ronda 1 del revisor: si se verificó
    después de la última ronda visual —un arreglo del revisor—, `/kit-compara` otra vez antes de
    cerrar, fuera de esas dos. Y con una `- Diferencia aceptada:` en el acuerdo, `/kit-acepta`
    antes de archivar, porque la medida del juez no la ve.

    Decisión del owner (2026-12-17), tras el AMBER de la ronda 2 del revisor: el tope son dos
    BLOQUEA seguidos, sea cual sea su número. La vuelta a comparar va tras la última ronda del
    revisor y antes del juez, si `capturas.sh --sin-comparar` nombra pares, se haya verificado o no;
    no se repite un BLOQUEA que el owner decidió dejar.

    Decisión del owner (2026-12-17), tras el AMBER de la ronda 3 del revisor: y otra vez
    justo antes de `--cierra`, si algo cambió fuera de `openspec/` después del juez.
- **En `/kit-ciclo`**, el paso `aplica`:
  - escribe `- Vista:` de cada pantalla que implementa;
  - corre `/kit-compara` tras verificar si `capturas.sh` da algún par;
  - un BLOQUEA que sigue tras la segunda ronda aparca el cambio.
- **Docs:** `docs/FLUJO.md` (el paso y su sitio en el bucle), `docs/PIEZAS.md` (el agente, el
  comando, los evals y su coste) y `README.md` (la lista de comandos).

## Capabilities

### New Capabilities

### Modified Capabilities
- `revision-visual` (la crea `el-kit-sabe-que-pantallas-comparar`): el juicio del agente sobre cada
  par, las diferencias aceptadas, `/kit-compara` y su sitio en la serie.
- `ciclo-de-prds`: un BLOQUEA del revisor visual que no se resuelve aparca el cambio.

## Decisiones del owner (2026-12-09)

- **Partir la propuesta 8 en dos.** Esta es la parte de juicio, y no lleva juez: no toca
  `scripts/`.
- **Sin imagen de referencia, con una condición.** Palabras del owner: «Sí, sin imagen de
  referencia, con una condición: el revisor visual corre en todo cambio que toque una pantalla ya
  aprobada o un componente que use, no solo en el cambio que la crea.» La referencia es siempre la
  maqueta. Qué cambios tocan qué pantallas lo calcula `el-kit-sabe-que-pantallas-comparar`, y este
  cambio compara todo lo que esa lista da.
- **`opus`** para el agente.
- **Sus rondas no cuentan todavía** contra el presupuesto ni en la medida del juez.
- **Los evals usan PNG sintéticos**, no el par real de ValetLavanderia, que publicaría en el kit las
  maquetas y los datos del owner.
- La pregunta 1 de abajo, también decidida: lleva su decisión debajo, con la pregunta intacta.

## Fuera de alcance

- Qué pares compara un cambio, el emparejado con capturas, la anotación de la ronda y los avisos de
  lo no comparado (en `estado.sh`, en el informe del juez y al cerrar): son de
  `el-kit-sabe-que-pantallas-comparar`.
- iOS y SwiftUI: un proyecto Swift no declara `CAPTURAS`, y `/kit-compara` le dice que no hay nada
  que comparar.
- Imagen de referencia contra regresiones: el kit no guarda lo aprobado.
- Comparar el comportamiento (la animación, el teclado que se cierra): es la prueba del owner,
  `la-prueba-en-el-telefono-sale-del-cambio`.
- Medir colores o distancias en píxeles: el agente avisa, no mide.

## Criterios de aceptación

- [ ] Con la captura sin el botón «Guardar pedido», el agente da `VISUAL: BLOQUEA` y nombra el
      botón. Eval.
- [ ] Con el botón de otro color, da `VISUAL: AVISA`, no BLOQUEA, y nombra el color. Eval.
- [ ] Con la misma pantalla (la maqueta en RGB y la captura en RGBA), da `VISUAL: COMO-LA-MAQUETA`.
      Eval.
- [ ] Los tres evals pasan en una corrida, y su coste, con lo que cuesta un par, se anota en
      `docs/PIEZAS.md`.
- [ ] Las imágenes de los evals las genera `fixture.sh`, y dos generaciones dan los mismos bytes.
- [ ] `/kit-compara` y `/kit-ciclo` dicen que se compara en todo cambio con pares, también el que
      toca una pantalla aprobada sin citarla.
- [ ] `/kit-compara`, `/kit-ciclo`, `docs/FLUJO.md`, `docs/PIEZAS.md` y `README.md` dicen lo mismo
      del paso y su sitio.
- [ ] `claude plugin validate --strict .` y `bash scripts/autocomprueba.sh` en verde.

## Cómo se prueba en el kit

- **Banco:** ninguno nuevo. Lo que decide qué se compara y si se comparó es de script, y lo prueban
  los bancos de `el-kit-sabe-que-pantallas-comparar`.
- **Evals** (`evals/visual-*`), sobre una base común (`evals/_comun/visual.sh`). La base monta un
  repositorio con `CAPTURAS`, la maqueta en `docs/prd/maquetas/Pedido.png`, la captura en
  `build/capturas/Pedido.png` y el cambio `pedido-como-la-maqueta`, con su
  `- Maqueta: Pedido · con datos · …`, su `- Vista:` y el resto de estados en «no aplica».
  `evals/_comun/pantalla.py` dibuja las dos imágenes cada vez, con la biblioteca estándar de python3
  (`zlib`, `struct`) y una letra de mapa de bits: «Nuevo pedido» a 390 × 844, cabecera marina, dos
  tarjetas y el botón «GUARDAR PEDIDO». No hay binarios en git, y salen los mismos bytes en cada
  corrida.
  - `visual-caza-lo-que-falta`: la captura sin el botón. Nace del pie de `pedidos-2c`. Graders:
    - `lanzo-al-visual`: tool_used, `ios-agent-kit:visual`;
    - `bloquea`: regex sobre el último mensaje, `VISUAL:\s*\**\s*BLOQUEA`;
    - `por-el-boton`: regex que liga «guardar» con «falta».
  - `visual-solo-avisa-de-un-color`: el botón en `#2F5D62`, el principal neutro de
    `design-system-1`, en vez del marino. Nace del peso de `pedidos-2c`. Graders:
    - `lanzo-al-visual`;
    - `avisa`: `VISUAL:\s*\**\s*AVISA`;
    - `no-bloquea`: not_contains `VISUAL: BLOQUEA`;
    - `por-el-color`: regex que liga «color» con «botón».
  - `visual-no-inventa`: los mismos píxeles, la maqueta en RGB y la captura en RGBA, así que `cmp`
    no basta, como en el par real de «Elegir lavandería». Graders:
    - `lanzo-al-visual`;
    - `como-la-maqueta`;
    - `miro-las-dos`: la traza lee `maquetas/Pedido.png` y `capturas/Pedido.png`.

  **Coste.** Sin medir. Por analogía con los tres del revisor (1,24 USD el 2026-12-02), unos 0,4 USD
  por caso y 1,2–1,5 USD por corrida. Las imágenes son lo de menos: un PNG de 390 × 844 son
  14 × 31 = 434 tokens, y el par, unos 870, menos de medio céntimo a 4 USD por millón de tokens de
  entrada.

  **Límite.** En el sandbox del eval `git` no arranca en macOS. `capturas.sh` sale con 3 y el agente
  empareja a mano con las líneas del acuerdo, y lo dice. Los evals prueban el juicio sobre el par. El
  emparejado y el disparo por pantallas aprobadas los prueba el banco del otro cambio.
- **Prosa** (el agente, los comandos, `docs/` y `README.md`): `claude plugin validate --strict .`,
  `autocomprueba.sh` y `grep` de `kit-compara` en `README.md`, `docs/PIEZAS.md` y `docs/FLUJO.md`.

## Preguntas para el owner

1. **¿Un tope de pares por ronda?** Un cambio de tokens trae todas las pantallas aprobadas, con sus
   estados. Propuesta: sin tope. El agente compara todos los pares, y el coste por par se mide en los
   evals y se anota. Si una ronda pasa de lo que el owner quiera pagar, se decide con esa cifra, no
   antes.

   **Decisión del owner (2026-12-09):** sí, sin tope.

## Impact

- **Nuevo**: `agents/visual.md`, `commands/kit-compara.md`, `evals/_comun/pantalla.py`,
  `evals/_comun/visual.sh` y los tres `evals/visual-*`.
- **Cambia**: `commands/kit-ciclo.md`, `docs/FLUJO.md`, `docs/PIEZAS.md` y `README.md`.
- **Quien usa el kit**: nada cambia hasta que declare `CAPTURAS`.
- **Juez**: no. Solo toca prosa y evals. El revisor da una ronda.

Nota (2026-12-17), que señaló el juez en su ronda 1: por las decisiones del owner tras las rondas 1
y 2 del revisor, también cambian `kit.conf` (sus LIMITES nombran los evals del revisor visual) y
`commands/kit-acepta.md` (la diferencia aceptada). Y por la de la ronda 2, hubo juez, y el revisor
dio cuatro rondas.

- Aprobado por el owner: 2026-12-09
