# Un PRD con pantallas trae su maqueta

Depende de: ninguno de esta serie. Comparte `scripts/ciclo.sh` y su banco con
`el-estado-del-ciclo-se-comprueba` y `las-auditorias-saben-cuando-parar`: el que se aplique después
rebasa sobre los otros. El formato de `- Maqueta:` lo fija este cambio, y lo leen
`el-kit-sabe-que-pantallas-comparar`, `el-revisor-visual-compara-con-la-maqueta` y
`la-prueba-en-el-telefono-sale-del-cambio`.

## Why

En ValetLavanderia la interfaz se construyó antes que su maqueta, y se rehízo cuando llegó:

- **El design system, a ciegas.** El PRD 03 dice «No hay maqueta» y pide «valores neutros y
  sobrios, fáciles de sustituir». `design-system-1` y `design-system-2` se archivaron el 29 nov
  con esos valores.
- **Las pantallas, encima.** Del 30 nov al 7 dic se construyeron lista de precios, ofertas,
  usuarios, configuración, clientes y el pedido sobre esos componentes. La única maqueta era la
  del pedido (`maqueta-pedido-en-la-puerta.dc.html`, commit `2f42e65`, 30 nov): una pantalla, un
  estado y solo en HTML.
- **La maqueta llegó después.** El PRD 03b y las maquetas de todas las pantallas entraron el
  7 dic (`a8b8f53`), y los tableros de las nueve que ya existían esa noche (`475eb5d`). El PRD 03b
  lo dice: «sus valores no pasaron a los tokens ni a los componentes: la app no se parece a
  ella». `ds-5` rehízo las nueve pantallas con 6 rondas del revisor (AMBER, GREEN, GREEN, AMBER,
  RED, GREEN) y 2 del juez.
- **Los estados no estaban en ninguna maqueta**, y cada uno costó una corrección:
  - *teclado abierto*: el PRD 10 añadió «Buscar con el teclado abierto» el 7 dic, con la pantalla
    ya construida, y de ahí salió el trozo 4 de `pedidos-2b`. «Entrar» dejaba el PIN fuera de la
    vista (`ds-5`), y la nota no dejaba cerrar el teclado (`pedidos-2e`).
  - *cargando*: «Nuevo pedido» se quedaba en blanco al entrar (`pedidos-2c`).
  - *vacío*: «Ofertas de hoy» sin ofertas era una línea de texto (`pedidos-2d`), y el estado vacío
    de cada destino lo pidió el owner al aprobar `ds-3` (su D3).
  - *cargando, error y vacío*: en la ronda 1 de `ds-5`, una pantalla apilada que no llegaba a su
    contenido no pintaba su cabecera.
- **El 8 dic** salieron `pedidos-2b`, `2c`, `2d` y `2e`, las cuatro correcciones de `pedidos-2`
  tras probar en el iPhone. `pedidos-2b` llevó 6 rondas del revisor.

`/kit-ciclo` propuso cada uno de esos PRDs sin mirar si traía maqueta. Hoy nada lo exige: ni
`ciclo.sh`, ni `docs/FLUJO.md`, ni una plantilla de PRD, porque no la hay.

## What Changes

- **Un PRD dice si tiene pantallas**, en una línea propia, como `Depende de:`:
  `Pantallas: <nombre>, <nombre>…` o `Pantallas: ninguna`.
- **Cada pantalla, su maqueta en cada estado.** Una línea por pantalla y estado:
  `- Maqueta: <pantalla> · <estado> · <ruta del PNG>`. Si un estado no aplica, la línea dice por
  qué: `- Maqueta: <pantalla> · teclado · no aplica: no tiene campos`.
  - Cinco estados obligatorios: `con datos`, `vacío`, `cargando`, `error` y `teclado`.
  - `con datos` no admite «no aplica».
  - Se pueden añadir otros estados (`buscando`, `guardado`); cada uno lleva su ruta.
  - La ruta va desde la raíz del repositorio y es un PNG que existe. Se sugiere guardarlas en
    `<PRDS>/maquetas/`: ahí no ensucian el árbol para el ciclo, como los PRDs.
- **El design system va antes.** `kit.conf` gana `DESIGN_SYSTEM`, la ruta del PRD del design system:
  - con ella, todo PRD lleva la línea `Pantallas:` antes de proponerse;
  - el PRD del design system cita al menos una maqueta, la de la que salen sus valores, y no se
    propone sin ella;
  - un PRD con pantallas no se aplica hasta que el del design system esté resuelto, como con un
    `Depende de:`;
  - un PRD con pantallas, sin `DESIGN_SYSTEM`, no se propone.

  Si `DESIGN_SYSTEM` nombra un fichero que no es un PRD de la carpeta, cuenta como resuelto si
  existe: es un design system hecho fuera de la serie.
- **`ciclo.sh` gana `espera-maqueta <prd>…`.** Un PRD al que le falta algo de lo anterior no se
  propone, y debajo sale qué falta, pantalla por pantalla y estado por estado. No frena al resto:
  los demás PRDs se proponen y se aplican. Es la primera línea solo cuando no queda nada más que
  hacer, después de `espera-aprobación` y antes de `terminado`.
- **`commands/kit-ciclo.md`:**
  - la acción `espera-maqueta`: enseña lo que falta y para;
  - en `propone`, la propuesta copia las líneas `- Maqueta:` de las pantallas que construye y
    escribe un criterio por cada una;
  - en «Lo que el ciclo no hace nunca»: dibujar una maqueta, o escribir una línea `- Maqueta:` o un
    «no aplica» sin que el owner lo pida nombrando el PRD.
- **`plantillas/prd.md.ejemplo`**, la primera plantilla de PRD del kit. Tiene la forma de los PRDs
  de ValetLavanderia (Por qué, Qué quiero, Fuera de alcance, Criterios, Cómo), con las marcas
  `Depende de:`, `Pantallas:` y `- Maqueta:`, y una nota para el PRD del design system.
- **`plantillas/kit.conf.ejemplo`**: `DESIGN_SYSTEM`, comentado, junto a `PRDS`.
- **`docs/FLUJO.md`**: en «Cuando partes de un PRD», la fila de las maquetas en la tabla PRD →
  propuesta y un párrafo sobre la maqueta y el design system. En «En ciclo», el paso de
  `espera-maqueta`. **`docs/PIEZAS.md`**, en `ciclo.sh`: las marcas nuevas, la acción y sus límites.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ciclo-de-prds`: un PRD con pantallas no se propone sin su maqueta en cada estado, y el design
  system va antes de la primera pantalla. Hay una plantilla de PRD con las marcas. `terminado`
  exige además que ningún PRD espere su maqueta.

## Fuera de alcance

- Hacer la maqueta. Ni el kit ni el ciclo la dibujan: la trae el owner.
- Comparar lo construido con la maqueta: es `el-revisor-visual-compara-con-la-maqueta`.
- La prueba del owner en el teléfono con cada estado: es `la-prueba-en-el-telefono-sale-del-cambio`.
- Leer la imagen. `ciclo.sh` comprueba que el fichero existe y es un PNG, no qué dibuja ni su tamaño.
- Comprobar que los trozos de un PRD se reparten todas sus maquetas.
- Los PRDs ya propuestos: solo se mira al proponer. Los de ValetLavanderia no cambian.
- `/kit-init`: no pregunta por `DESIGN_SYSTEM`. La plantilla lo enseña.
- Proyectos sin `DESIGN_SYSTEM` cuyos PRDs no escriben `Pantallas:`: se comportan como hoy, también
  el propio kit (`PRDS="openspec/prd"`).

## Criterios de aceptación

- [ ] Con `DESIGN_SYSTEM` y un PRD sin `Pantallas:`, la primera línea es `espera-maqueta <prd>` y
      debajo dice que falta esa línea. Sin `DESIGN_SYSTEM`, el mismo PRD da `propone`. Banco.
- [ ] Un PRD con `Pantallas: Pedido` y sin la maqueta de `vacío` da `espera-maqueta`, y debajo
      nombra `Pedido · vacío`. Con las cinco en disco, o con «no aplica: <motivo>», da `propone`.
      Banco.
- [ ] Una `- Maqueta:` cuya ruta no existe cuenta como que falta. Banco.
- [ ] `con datos` con «no aplica», o un «no aplica» sin motivo, cuentan como que falta. Banco.
- [ ] El PRD del design system sin ninguna maqueta da `espera-maqueta`. Banco.
- [ ] Un PRD con pantallas, aprobado, no se aplica mientras el del design system no esté resuelto,
      y sale en «bloqueados» con `espera a: <PRD del design system>`. Banco.
- [ ] Un PRD que espera maqueta no frena al siguiente: se propone el siguiente que esté listo.
      Banco.
- [ ] Sin nada más que hacer y un PRD esperando maqueta, la primera línea es `espera-maqueta`, no
      `terminado`. Banco.
- [ ] Los casos de hoy de `verifica-ciclo.sh` siguen en verde sin tocarlos, también con
      `/bin/bash` 3.2.
- [ ] `plantillas/prd.md.ejemplo` existe con las tres marcas, y `grep` de `^Pantallas:` y
      `^- Maqueta:` da sus líneas.
- [ ] `commands/kit-ciclo.md`, `docs/FLUJO.md` y `docs/PIEZAS.md` describen la acción, las marcas
      y `DESIGN_SYSTEM`.
- [ ] `bash scripts/verifica.sh` del kit en verde: shellcheck, `autocomprueba.sh` y `claude plugin
      validate --strict .` incluidos.

## Cómo se prueba en el kit

- **Banco** (`scripts/verifica-ciclo.sh`): lo que decide `ciclo.sh` es determinista. Casos nuevos,
  cada uno con el fallo de ValetLavanderia del que nace:
  1. «un PRD con pantallas sin la maqueta de un estado no se propone: `espera-maqueta`, con lo que
     falta». Nace del teclado abierto del pedido, que llegó después de la pantalla (`pedidos-2b`).
  2. «con cada estado en disco, o «no aplica» con motivo, se propone». Es la otra mitad del 1.
  3. «una maqueta citada que no está en disco cuenta como que falta». En el PRD 10,
     `referencias/maquetas/PedidoBuscando.png` no existe ni desde la raíz ni desde `docs/prd/`:
     está en `siguientes/referencias/`.
  4. «`con datos` no admite «no aplica», y un «no aplica» sin motivo cuenta como que falta». **Sin
     fallo propio**: cierra la salida que abre el caso 2.
  5. «con `DESIGN_SYSTEM`, un PRD sin `Pantallas:` espera». Nace del PRD 03, que siguió sin maqueta
     porque nadie preguntó.
  6. «sin `DESIGN_SYSTEM`, un PRD sin `Pantallas:` se propone como hoy». Protege las series que ya
     existen, la del propio kit incluida.
  7. «el PRD del design system sin ninguna maqueta no se propone». Nace del PRD 03.
  8. «un PRD con pantallas no se aplica hasta que el del design system esté resuelto». Nace de las
     nueve pantallas que `ds-5` rehízo.
  9. «el que espera maqueta no frena al siguiente». El PRD 04 (cálculo del pedido) no tiene
     pantallas, y no tenía por qué esperar a la maqueta del 03.
  10. «sin nada más que hacer, `espera-maqueta`, no `terminado`». **Sin fallo propio**: sin él, la
      serie se daría por acabada con PRDs sin proponer.
- **Evals:** ninguno. `/kit-ciclo` solo obedece la primera línea de `ciclo.sh`, y esa decisión es
  del banco. Lo que el comando escribe en la propuesta (las líneas copiadas y un criterio por cada
  una) es prosa sin eval: se comprueba la primera vez que se use en un proyecto.
- **Prosa** (`docs/FLUJO.md`, `docs/PIEZAS.md`, la plantilla de PRD y `commands/kit-ciclo.md`): sin
  banco ni eval. Comprobación mecánica: `grep` de las marcas en la plantilla, `autocomprueba.sh` y
  `claude plugin validate --strict .`.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿Los cinco estados son obligatorios para toda pantalla?** Propuesta: sí, con «no aplica:
   motivo» como salida. Obligar a escribir el motivo es lo que hace pensar el estado antes de
   construir. Con menos, `cargando` y `error` serían los primeros en caer, y son los de la ronda 1
   de `ds-5`.
2. **¿Se activa con `DESIGN_SYSTEM` o en todo proyecto?** Propuesta: con `DESIGN_SYSTEM`. Sin
   ella, un proyecto sin interfaz (el propio kit) tendría que escribir `Pantallas: ninguna` en cada
   PRD. El coste es que una app que no la declare se queda como hoy; lo dice la plantilla.
3. **¿Solo PNG?** Propuesta: sí, la ruta apunta a un PNG, y el HTML puede ir al lado. Un PNG lo
   abre cualquiera y lo puede comparar el revisor visual. El HTML del lienzo es la referencia de
   comportamiento, no de aspecto.
4. **¿Quién escribe las líneas `- Maqueta:` y los «no aplica»?** Propuesta: el owner, o el agente
   cuando el owner se lo pide en el chat nombrando el PRD, como la aprobación. Un «no aplica» es una
   decisión de producto.
5. **¿Un PRD que espera maqueta para la serie entera?** Propuesta: no. Se proponen y se aplican los
   demás, y la serie para en `espera-maqueta` solo cuando no queda nada más.

Decisión del owner (2026-12-16): `espera-owner`, que se archivó después de escribir esta propuesta,
va antes que `espera-maqueta`: el orden queda `espera-aprobación` → `espera-owner` →
`espera-maqueta` → `terminado`. Lo fija un escenario más del delta y su caso de banco.

## Impact

- **Cambia**: `scripts/ciclo.sh` (marcas, acción, dependencia implícita y su cabecera de límites),
  `scripts/verifica-ciclo.sh` (casos nuevos), `commands/kit-ciclo.md`, `plantillas/kit.conf.ejemplo`,
  `docs/FLUJO.md`, `docs/PIEZAS.md`.
- **Nuevo**: `plantillas/prd.md.ejemplo`.
- **Quien usa el kit**: nada cambia hasta que declare `DESIGN_SYSTEM` o escriba `Pantallas:`. En
  ValetLavanderia, `DESIGN_SYSTEM` nombraría el 03 y el 03b, ya resueltos. Los PRDs 11 a 15, hoy en
  `docs/prd/siguientes/`, necesitarán sus líneas al entrar en la serie; sus tableros ya existen en
  `docs/prd/siguientes/referencias/maquetas/`, pero ninguno de vacío, cargando o error.
- **Juez**: toca `scripts/`, así que pasa una ronda, ceñida a los casos de banco. El revisor da una.

- Aprobado por el owner: 2026-12-09
