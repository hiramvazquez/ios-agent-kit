# Lo que se pide a mitad va al siguiente

Depende de: nada. Comparte `commands/kit-ciclo.md`, `docs/FLUJO.md` y la spec `ciclo-de-prds` con el
resto del kit.

## Why

En ValetLavanderia, lo que el owner pidió a mitad de un cambio, sin ser un fallo de ese cambio,
entró en él y costó rondas del revisor por encima del presupuesto. Medido el 2026-12-17 sobre los 55
cambios (126 rondas del revisor y 68 del juez), leyendo sus `tasks.md` y `proposal.md` y la
bitácora:

- **`clientes-2`, rondas 4 y 5.** En la prueba 6.1, el owner renegoció buscar la dirección de un
  enlace sin coordenadas y «Pegar enlace de mapas». Las dos rondas, fuera del presupuesto y
  aceptadas por él (`tasks.md:174`, `:183`).
- **`ds-5`, rondas 4 a 6.** El owner añadió a mitad los tableros de nueve pantallas ya hechas
  (`proposal.md`, «Los tableros de las pantallas que ya existían») y autorizó cada ronda
  (`tasks.md:137`, `:147`).
- **`pedidos-2e`, ronda 3.** La cabecera de «Clientes», vista en el Realme: «Dentro de pedidos-2e»,
  con una ronda más sobre el presupuesto agotado (`proposal.md`, «Ampliación»).

Seis rondas en tres cambios, y en los tres lo decidió el owner sabiendo que costaba una ronda. Es
que el kit solo le ofrece esa salida: la fila «el alcance creció a mitad» de `docs/FLUJO.md` pide
«la enmienda por escrito», es decir, meterlo. Nada dice que lo nuevo pueda esperar a su propio
cambio.

## What Changes

- **Lo que pide el owner mientras se aplica un cambio, si no es un fallo de ese cambio, no entra en
  él.** Se anota al final de su `tasks.md`, o del `proposal.md` si no lleva lista, y se sigue con lo
  acordado:

  ```markdown
  - Para el siguiente: 2026-12-03 · buscar la dirección de un enlace sin coordenadas
  ```

- **Un fallo del propio cambio** es lo que su acuerdo ya pedía y no hace, o lo que el cambio rompió.
  Eso se arregla dentro, como hoy. En la duda, el agente pregunta al owner con las dos salidas.
- **El owner puede forzarlo** nombrándolo para este cambio. Entra con la enmienda de siempre, por
  escrito y con `- Decisión del owner (AAAA-MM-DD): …`; el acuerdo cambia, y eso ya pide al juez.
- **Antes de cerrar**, cada `- Para el siguiente:` sin flecha se propone como cambio nuevo, con
  `- Pedido a mitad de: <cambio> · <fecha>` y la `- PRD:` del actual si la lleva, que espera la
  aprobación del owner. La línea gana `→ <cambio nuevo>`. Es lo mismo que ya hace una falla de la
  prueba en el teléfono (`- Sale de la prueba:`).
- **`rodaja.sh --cierra` no cierra** mientras quede una sin flecha, o con flecha a un cambio que no
  existe: tras archivar, nadie la volvería a leer.
- **`/kit-estado`** dice, en cada cambio activo, cuántas quedan sin proponer.
- **En `/kit-ciclo`**, la entrada de la bitácora gana `- siguiente:` con los cambios que abrió.
- `- Para el siguiente:` queda **fuera de la huella del acuerdo**: no cambia lo acordado.
- **La regla inyectada en cada turno** lo dice, porque la petición llega a mitad de la sesión, donde
  ningún comando está cargado.

## Lo que se midió

**Esta propuesta**, sobre los tres casos de arriba: 6 rondas del revisor en bruto y 0 del juez.

- **Neto, 3.** Supuesto: cada petición movida cuesta al menos una ronda en su cambio nuevo, y son
  tres. Es un suelo: en Valet, `pedidos-2c`, `2d` y `2e`, que salen de pruebas del owner, costaron
  1, 2 y 3 rondas.
- **Neto, ≈0, si el cambio nuevo repite los hallazgos.** En `ds-5` y `clientes-2` las rondas de más
  fueron AMBER y RED sobre el código nuevo: habrían salido igual en su propio cambio.
- **Y 0 si el owner lo fuerza**, como hizo en los tres. La regla cambia la salida por defecto, no su
  decisión.

Lo que no depende de esas rondas: el cambio en curso se cierra dentro de su presupuesto, el juez
mide lo acordado y no una ampliación, y lo nuevo llega con su propuesta, su tipo y su presupuesto.

**Dudosos, no sumados:** 7 rondas del revisor y 2 del juez en que se mezclan una petición del owner
y un fallo del cambio: `ds-3` R3 a R5, `ds-5` R3, `ofertas-2` R3, `pedidos-2` R3, `navegacion-2` R3
y su J1, y la J1 de `clientes-2`.

**Medidas a la vez y descartadas.** Decisión del owner (2026-12-17): no se proponen. Quedan aquí
para no volver a ellas sin datos nuevos.

- **Tamaño máximo**, partir al proponer un cambio con más de una pantalla o más de 8 tareas: 10
  rondas en bruto, −39 en neto. 27 de los 55 cambios pasan el umbral, y partirlos saca 49 trozos
  más, cada uno con su ronda; aplicada solo a los 6 que superaron la cifra de su tipo, −14. El caso
  de 6 rondas, `pedidos-2b`, ya iba en cuatro trozos revisados por separado: partido en cuatro
  cambios habría costado lo mismo. El otro de 6, `ds-5`, debe tres rondas a lo de arriba, no a su
  tamaño.
- **Revisión del diseño antes de aplicar**: 5 rondas del revisor y 1 del juez con un hallazgo de
  diseño de verdad (`revision-2b`, `auditoria-2`, `ofertas-1`, `clientes-3`, `catalogo-3`),
  repartidas por los tipos. −50 si cada cambio paga su ronda, −23 solo en los grandes. Valet no
  declara `ARQUITECTURA` ni `REFERENCIAS`, y el error de diseño más caro estaba en la propia
  `docs/ARQUITECTURA.md`: la pila única de D3, corregida en `navegacion-2`. Una revisión contra ella
  lo habría dado por bueno.

**Límites de la medida.** `tasks.md` guarda el arreglo y no siempre el hallazgo, ni separa siempre
fallo de alcance, y el informe del revisor no está en el repositorio. Lo clasificó quien escribe
esta propuesta, no el owner.

## Capabilities

### New Capabilities

- `peticiones-a-mitad`: qué pasa con lo que pide el owner mientras se aplica un cambio.

### Modified Capabilities

- `ciclo-de-prds`: la entrada de la bitácora nombra los cambios que abrió (requisito nuevo).
- `estado-del-kit`: cuántas peticiones quedan sin proponer en cada cambio activo.

## Fuera de alcance

- Decidir por el owner qué es un fallo y qué es alcance: el agente lo propone y, en la duda,
  pregunta.
- Cómo se abre un cambio por una falla de la prueba en el teléfono: ya va aparte.
- Un hook que impida editar fuera del acuerdo: el texto no dice qué es alcance.
- Lo que el agente se da a sí mismo, «ya que estamos»: ya lo prohíbe la regla inyectada.
- El tamaño máximo y la revisión del diseño: medidos arriba y descartados.

## Criterios de aceptación

- [ ] Con una `- Para el siguiente:` sin flecha, o con flecha a un cambio que no existe,
  `rodaja.sh --cierra` sale con error, nombra la línea y no escribe nada; con la flecha a un cambio
  que existe, activo o archivado, cierra. (banco)
- [ ] La línea no mueve la huella del acuerdo ni cuenta como ronda, también en un cambio sin
  `tasks.md`. (banco)
- [ ] `/kit-estado` dice cuántas quedan sin proponer en cada cambio activo, y nada si no hay.
  (banco)
- [ ] La regla inyectada nombra lo que pide el owner a mitad. (banco)
- [ ] `docs/FLUJO.md` y `commands/kit-ciclo.md` dicen lo mismo: el fallo, dentro; la petición, al
  siguiente; el owner puede forzarla. La fila «el alcance creció a mitad» de la tabla lo recoge.
  (lectura)
- [ ] Verificación en verde, `openspec validate --strict`, `claude plugin validate --strict .` y
  `autocomprueba.sh`.

## Cómo se prueba en el kit

Con el banco: `verifica-rodaja.sh` para `--cierra` y la huella, `verifica-estado.sh` para el
recuento y `verifica-contexto.sh` para la regla. Cada caso cita de dónde sale: «Valet, `clientes-2`,
rondas 4 y 5 (2026-12-03): lo renegociado en la prueba 6.1 entró en el cambio».

## Preguntas para el owner

1. **El nombre de la línea**: `- Para el siguiente:`. ¿Otro?
2. **¿Un cambio por petición?** Propuesta: sí, como las fallas de la prueba en el teléfono. Si
   varias tocan lo mismo, quien propone puede juntarlas en uno, y lo dice.
3. **¿`--cierra` se niega o solo avisa?** Propuesta: se niega. Un aviso al cerrar se pierde, y tras
   archivar la línea ya no la lee nadie.

Decisión del owner (2026-12-17): las tres, con la propuesta. La línea es `- Para el siguiente:`; un
cambio por petición, que quien propone puede juntar con otras si tocan lo mismo, diciéndolo; y
`--cierra` se niega.

## Impact

- **Cambia**: `scripts/lib-kit.sh` (una línea más fuera de la huella, y el recuento),
  `scripts/rodaja.sh` (`--cierra`), `scripts/estado.sh`, `scripts/inyecta-contexto.sh`,
  `commands/kit-ciclo.md`, `docs/FLUJO.md`, y los bancos `verifica-rodaja.sh`, `verifica-estado.sh`
  y `verifica-contexto.sh`.
- **Quien usa el kit**: un cambio sin `- Para el siguiente:` no nota nada. La regla inyectada crece
  en una línea por turno.
- **Juez**: sí, porque toca `scripts/`.

- Tipo: transversal
- Aprobado por el owner: 2026-12-17 · /kit-aprueba
