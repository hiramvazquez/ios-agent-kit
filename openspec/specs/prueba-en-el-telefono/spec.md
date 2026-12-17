# prueba-en-el-telefono Specification

## Purpose

Que lo que el owner prueba en su teléfono salga del acuerdo de cada cambio, en Release, y que cada
cosa que falle allí se convierta en un cambio ligado al que falló, con lo que vio. Lo que **no**
pretende: compilar, instalar ni medir nada en el teléfono, ni decidir si lo que el owner vio es un
fallo. Eso es del owner.

## Requirements

### Requirement: La lista sale del acuerdo

`/ios-agent-kit:kit-telefono <cambio>` SHALL escribir la última sección del `tasks.md`, «En el teléfono», con
tareas del owner:
- una por pantalla que el acuerdo construye o cambia y por teléfono de `TELEFONOS`;
- una por criterio que solo se ve en el dispositivo.

NO SHALL añadir pantallas ni criterios que el acuerdo no nombre. Sin ninguna de las dos cosas, SHALL
no escribir nada y decirlo.

#### Scenario: Una pantalla, dos teléfonos

- **WHEN** el acuerdo construye «Nuevo pedido», con `- Maqueta:` de sus estados, y `TELEFONOS` es
  `iPhone, Realme`
- **THEN** la sección lleva una tarea `Owner, en iPhone · Release:` y otra
  `Owner, en Realme · Release:` sobre «Nuevo pedido»
- **AND** cada una nombra la ruta de cada estado con maqueta, y ninguno con «no aplica»

#### Scenario: Un criterio del teclado

- **WHEN** un criterio dice que tocar fuera de la nota cierra el teclado
- **THEN** la sección lleva una tarea por teléfono para ese criterio

#### Scenario: Un cambio sin pantallas

- **WHEN** el acuerdo solo toca un Store y sus criterios se prueban con tests
- **THEN** no escribe ninguna tarea del owner, y dice que no hay nada que probar en el teléfono

### Requirement: La pantalla se prueba en Release, entrando y volviendo

Cada tarea de una pantalla SHALL llevar `· Release` en su dispositivo y SHALL pedir entrar y volver
tres veces: sin panel en blanco, sin brinco y sin que la pantalla cambie mientras se va. Con la
comparación por palabras de `pendientes-del-owner`, un resultado sin «Release» no la contesta.

#### Scenario: Probada en depuración

- **WHEN** el resultado de `Owner, en iPhone · Release:` dice `iPhone 15 Pro · depuración · bien`
- **THEN** no cuenta como contestada

### Requirement: Sin teléfonos declarados no hay lista

Sin `TELEFONOS` en `kit.conf`, `/kit-telefono` NO SHALL escribir la lista: SHALL decir que falta y
cómo se declara. Cada teléfono SHALL escribirse como el owner lo escribe en sus resultados.

#### Scenario: Un proyecto sin la variable

- **WHEN** `kit.conf` no tiene `TELEFONOS` y el acuerdo construye una pantalla
- **THEN** `tasks.md` no cambia, y `/kit-telefono` dice que falta `TELEFONOS`

### Requirement: Cada falla abre un cambio ligado

Por cada resultado `falla:` sin cambio, `/kit-telefono` SHALL proponer un cambio del mismo PRD:
- con `- PRD:` y `- Sale de la prueba: <cambio> · <tarea>`;
- con el resultado y las capturas del owner en su Why;
- con una primera tarea que lo reproduzca fuera del teléfono o diga que no se reproduce;
- con la misma prueba como última tarea.

SHALL añadir `→ <cambio nuevo>` al resultado, y NO SHALL escribir un PRD ni aplicarlo sin
aprobación.

#### Scenario: El teclado de la nota no se cierra

- **WHEN** el owner dice que la 6.2 de `pedidos-2c` falla en su iPhone, en Release: el teclado de
  la nota no se cierra
- **THEN** existe un cambio nuevo con `- PRD:` de `pedidos-2c` y
  `- Sale de la prueba: pedidos-2c · 6.2`
- **AND** su última tarea es la 6.2, en el mismo teléfono
- **AND** el resultado de la 6.2 termina en `→ <cambio nuevo>`

#### Scenario: El ligado ya está propuesto

- **WHEN** hay un cambio activo con `- Sale de la prueba: pedidos-2c · 6.2` y el resultado de la 6.2
  aún no lleva su `→`, porque la vuelta que lo propuso se cortó
- **THEN** no se propone otro: el resultado de la 6.2 termina en `→ <ese cambio>`

#### Scenario: Todo bien

- **WHEN** el owner dice que todas las pruebas salieron bien
- **THEN** se anotan sus resultados, y no se propone ningún cambio
