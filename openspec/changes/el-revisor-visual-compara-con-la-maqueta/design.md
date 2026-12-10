# Design

## Context

- **Lo que da `el-kit-sabe-que-pantallas-comparar`:**
  - `capturas.sh <cambio>`: la lista de pares que tocan, con una línea por par (`par`,
    `sin captura`, `vieja`, `ambigua`, `no aplica`, `sin vista`), los del cambio y los de las
    pantallas aprobadas que toca, con el fichero que las trae;
  - `capturas.sh --comparada <cambio> <VEREDICTO>`, que anota la ronda atada al diff de la firma;
  - los avisos de `estado.sh` y `rodaja.sh --cierra` cuando falta comparar.
- **Los agentes del kit leen texto.** El revisor (`agents/reviewer.md`) lee el diff, y el juez, el
  acuerdo. Claude Code abre un PNG con `Read` y se lo pasa al modelo como imagen.
- **El par real de ValetLavanderia** (`elegir-negocio.png` frente a `ElegirLavanderia.png`) mide
  390 × 844 las dos, en RGBA la captura y en RGB el tablero. Tiene diferencias de las tres clases:
  - bloquean: faltan «HOLA, ROSA» y las direcciones, sobra «Salir», «2» frente a «dos» y
    «Administrador» frente a «Dueña»;
  - avisa: la altura de la cabecera;
  - se ignora: la familia de la letra.

## Goals / Non-Goals

**Goals:**
- Que la comparación la haga un agente con contexto fresco, en cada cambio con pares, y no una
  persona después.
- Que lo que bloquea sea discreto (qué hay, en qué orden, qué dice), y que lo que es cuestión de
  grado llegue al owner sin parar el trabajo.

**Non-Goals:**
- Distinguir dos tonos parecidos o medir espacios.
- Decidir qué pares hay que comparar: lo dice `capturas.sh`.

## Decisions

### D1. Qué bloquea y qué avisa

El agente recorre la maqueta de arriba abajo, elemento a elemento (cabecera, cada bloque, cada
control, el pie), y busca cada uno en la captura:

- **bloquea** lo que cambia qué hay en la pantalla: falta, sobra, el orden o el texto;
- **avisa** de lo que cambia cómo se ve: color, tamaño o espacio;
- **ignora** la barra de estado del sistema, que el test en la JVM no pinta, y la familia de la
  letra, que la JVM no tiene si el proyecto no la empaqueta.

Los datos de ejemplo son parte del texto: el test pinta los de la maqueta, y eso hace comparable el
par. Si todos los textos difieren, el agente lo dice en una línea («la captura no usa los datos de
la maqueta») en vez de listarlos uno a uno.

- **Descartado:** que todo bloquee. En `pedidos-2c`, el peso de otro color iba junto al pie
  cambiado. Si las dos cosas paran igual, el agente bloquearía casi todos los pares y se dejaría de
  leer.
- **Descartado:** un umbral («el color bloquea si es muy distinto»). No hay umbral que el modelo
  aplique igual dos veces. Un design system sin aplicar sale como una lista larga de avisos, y la
  lee el owner.

### D2. Entrada y salida del agente

**Entrada:** la salida de `capturas.sh` y el `proposal.md` (por las `- Diferencia aceptada:`). Con
`capturas.sh` en 3 por no poder ejecutar git, el agente empareja a mano con las `- Maqueta:` del
acuerdo. Dice que la frescura de las capturas no se comprobó, y no puede ver las pantallas
aprobadas que el cambio toca.

**Salida:**
- una línea por diferencia: `BLOQUEA · falta: botón «GUARDAR PEDIDO» (pie)`, `AVISA · color: …`;
- las aceptadas, aparte;
- la última línea, `VISUAL: <veredicto> · N pares · B bloqueos · A avisos`.

Tiene las mismas herramientas que el revisor (`Read`, `Grep`, `Glob`, `Bash`) y no edita.

### D3. El comando y sus rondas

`/kit-compara` va después de `/kit-verifica`, porque `capturas.sh` necesita su firma, y antes de
`/kit-revisa`, porque arreglar la pantalla cambia el diff que se revisa. Corre `capturas.sh`, lanza
al agente si hay algún par y anota con `capturas.sh --comparada`. Como la ronda queda atada al diff,
tras un arreglo hay que verificar otra vez antes de la ronda 2. Son dos rondas: una, y otra tras
arreglar.

- Sin pares, dice que el cambio no toca ninguna pantalla con maqueta, y no lanza al agente.
- Con `sin vista` en una pantalla del propio cambio, pide la línea antes de comparar.

### D4. Las diferencias aceptadas mueven la huella

`- Diferencia aceptada:` va en el acuerdo del cambio que la necesita, también cuando la pantalla es
una aprobada que el cambio toca de paso. Mueve la huella: aceptar algo distinto de la maqueta cambia
lo acordado, y la medida del juez lo tiene que ver. Si la diferencia ha de durar, lo que toca es
redibujar la maqueta. La línea vale solo para este cambio.

### D5. Lo aprobado no se guarda

Decisión del owner (2026-12-09). La referencia es la maqueta. Lo aprobado queda vigilado porque cada
cambio que toca su vista o un componente que usa vuelve a compararse con ella. La regresión de
píxeles entre versiones es otra pregunta, y la contesta un `paso` del proyecto (Roborazzi o
similar).

### D6. En la serie

En `aplica`, `/kit-ciclo`:
1. escribe la `- Vista:` de cada pantalla que implementa;
2. verifica;
3. corre `/kit-compara` si `capturas.sh` da algún par;
4. corre `/kit-revisa`.

Un BLOQUEA tras la segunda ronda aparca el cambio con `- Aparcado: BLOQUEA del revisor visual`. En
la bitácora, `visual:` lleva las rondas con su veredicto, o «sin comparar: el proyecto no declara
CAPTURAS».

### D7. Los evals

- **Imágenes generadas, no commiteadas.** `evals/_comun/pantalla.py` dibuja con la biblioteca
  estándar:
  - un PNG escrito con `zlib` y `struct`;
  - rectángulos y una letra de mapa de bits de 5 × 7 a escala 3, en mayúsculas y sin acentos.

  Recibe la variante (`completa`, `sin-boton`, `boton-neutro`) y el formato (`rgb`, `rgba`). Sin
  fecha ni aleatoriedad, da los mismos bytes cada vez. `fixture.sh` lo llama al montar el caso.
- **Tres casos, por parejas.** El que debe bloquear va con el que no debe inventar. El de color
  separa «bloquea» de «avisa», que es el juicio nuevo.
- **Graders** de los tipos que ya usan los evals del revisor: `tool_used` para el agente lanzado y
  `regex` sobre el último mensaje para el veredicto y lo que nombra. Ninguno es `llm`: el veredicto
  va en una línea con formato fijo.
- **Sin eval del disparo.** En el sandbox no hay git, así que `capturas.sh` no calcula qué
  pantallas aprobadas toca un cambio. Eso lo prueba el banco de `el-kit-sabe-que-pantallas-comparar`.

## Risks / Trade-offs

- **[El modelo ve mal un detalle pequeño]** → Un icono o una línea de borde pueden escaparse a 434
  tokens por imagen. Bloquea lo que se ve a simple vista, que es lo que vio el owner en el teléfono.
  Lo fino es de una referencia de píxeles.
- **[Muchos pares en un cambio de tokens]** → Trae todas las pantallas aprobadas con sus estados.
  Quince pares son unos 13.000 tokens de imagen, menos de 0,06 USD a 4 USD por millón. Lo caro es el
  razonamiento, que crece con los pares. Sin tope, por decisión del owner (2026-12-09); el coste
  por par se mide en los evals y se anota.
- **[El sandbox no tiene git]** → Los evals prueban el juicio, no el emparejado ni el disparo. Lo
  dice `docs/PIEZAS.md`, como el límite de los evals del revisor.
- **[Un proyecto Swift no compara]** → Lo dice el fuera de alcance, y `/kit-compara` lo dice al
  invocarlo.
