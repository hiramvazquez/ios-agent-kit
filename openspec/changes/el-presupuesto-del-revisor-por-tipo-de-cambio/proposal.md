# El presupuesto del revisor, por tipo de cambio

- Depende de: ninguno de esta serie. Comparte `docs/FLUJO.md` y `commands/kit-ciclo.md` con
  `kit-aprueba-escribe-la-aprobacion`, y `scripts/estado.sh` con `el-estado-del-ciclo-se-comprueba`,
  en secciones distintas.

## Why

En ValetLavanderia el presupuesto del revisor casi nunca dependió del cambio. Medido el 2026-12-09
sobre las líneas `- Ronda N del revisor:` y `- Presupuesto del revisor:` de sus 55 cambios con
alguna ronda (51 archivados y pedidos-2b a 2e):

- 42 de 55 declararon 2 rondas al empezar, fuera cual fuera el cambio.
- 12 superaron ese primer presupuesto: design-system-1, ofertas-2, auditoria-3, pruebas-1,
  tercera-1, clientes-2, clientes-3, ds-3, ds-5, pedidos-2, navegacion-2 y pedidos-2e. Cada vez el
  owner tuvo que decidir otra ronda en el chat. La bitácora cuenta dos más cuyo acuerdo no lo
  dice (datos-1 y revision-2b).

La tabla de `docs/FLUJO.md` decide por lo que se pone bajo juicio —código con tests, sin tests,
prosa—, y en una app casi todo es «código con tests»: 1–2. Pero las rondas reales sí dependen de
qué toca el cambio. Clasificados con el criterio de abajo:

| tipo | cambios | rondas, mediana | el 75 %, en | dentro de la cifra del owner |
|---|---|---|---|---|
| dominio | 22 | 2 | 2 o menos | 21 de 22 en 2 |
| interfaz | 16 | 2 | 3 o menos | 14 de 16 en 3 |
| transversal | 16 | 3 | 4 o menos | 13 de 16 en 4 |
| prosa | 1 | 1 | 1 | — |

Las cifras del owner —dominio 2, interfaz 3, transversal 4— salen de los datos: son el percentil
75 de cada tipo. Con ellas, los que habrían pedido otra ronda bajan de 12 a 6. Esos 6 los alargó
el owner: tras su prueba en el teléfono, tras el juez o para revisar en trozos (detalle en
`design.md`). Para eso está la parada.

## What Changes

- **`docs/FLUJO.md`, «Cuántas rondas merece esto»**: la tabla pasa a decidir por el tipo del
  cambio, con el criterio de cada tipo escrito en ella. Sustituye a la de hoy: una norma, un sitio.
  - **transversal · 4**: cambia algo de lo que dependen todas las pantallas o todos los módulos —la
    navegación, la cáscara, el contenedor o la raíz de composición, `foundation`, las reglas de
    módulos, el build— o rehace a la vez pantallas de varias features.
  - **interfaz · 3**: cambia lo que se ve o cómo se usa una pantalla o el design system, aunque
    traiga su lógica y sus datos.
  - **dominio · 2**: reglas de negocio, datos, sincronización o servidor. Ninguna pantalla cambia
    de aspecto ni de navegación; un texto de error sí puede.
  - **prosa · 2, y prepárate para parar**: no toca código —reglas, `AGENTS.md`, docs, un prompt—.
    Es la fila de hoy, sin cambios.
  - Si encajan dos, manda el de más rondas. El tamaño no cuenta.
  - La tabla presupuesta las rondas del **revisor**. El juez conserva su tope, que vive en
    `agents/aceptacion.md`.
- **El tipo se declara en la propuesta**, con una línea propia en `proposal.md`:
  `- Tipo: dominio | interfaz | transversal | prosa`. La escribe quien propone y el owner la
  aprueba con el resto del acuerdo. Así el presupuesto lo ve el owner antes de aprobar, y no lo
  escribe después quien orquesta, solo.
- **`commands/kit-revisa.md`**: la línea de presupuesto lleva la cifra del tipo. Si la propuesta no
  trae tipo, se decide con el criterio de la tabla, se escribe y se le dice al owner antes de la
  primera ronda.
- **`commands/kit-ciclo.md`**, acción `propone`: el `proposal.md` lleva `- Tipo:` junto a `- PRD:`.
- **`plantillas/openspec-config.yaml.ejemplo`**: una regla de `proposal` que pide la línea y remite
  a la tabla, para que llegue también a un `openspec-propose` fuera del ciclo.
- **`scripts/lib-kit.sh`** lee el tipo del `proposal.md` y la cifra de ese tipo de la tabla de
  `docs/FLUJO.md` del kit: la norma sigue en un solo sitio.
- **`scripts/rodaja.sh --revisada`**:
  - sin línea de presupuesto y con tipo, sigue diciendo que no hay presupuesto declarado y además
    dice cuántas rondas da su tipo y cómo escribirlo. No lo supone: no cuenta contra él;
  - en la ronda 1, si el presupuesto declarado no es el de su tipo, lo dice. No bloquea.
- **`scripts/estado.sh`**: la línea del revisor dice el tipo de cada cambio activo y, si no hay
  presupuesto o difiere, la cifra del tipo.
- **`docs/PIEZAS.md`**, en `rodaja.sh` y `estado.sh`: que leen el tipo, y su límite.

## Capabilities

### New Capabilities

### Modified Capabilities
- `coste-del-juicio`: la tabla presupuesta por tipo de cambio; el tipo se declara en la propuesta;
  `rodaja.sh --revisada` sugiere la cifra del tipo y dice cuándo el presupuesto difiere de ella.
- `estado-del-kit`: `/kit-estado` dice el tipo de cada cambio activo junto a sus rondas.

## Fuera de alcance

- El tope del juez y cuándo está indicado.
- Que el kit suponga un presupuesto: la línea `- Presupuesto del revisor:` sigue siendo lo único
  que cuenta.
- Bloquear una ronda por encima del presupuesto, o un presupuesto distinto del de su tipo.
- Clasificar el tipo por los ficheros: lo decide quien propone y lo aprueba el owner.
- Reescribir los acuerdos ya archivados o los activos de ningún proyecto.
- El `openspec/config.yaml` de los proyectos ya preparados: la plantilla solo la copia `/kit-init`.
- Este repositorio: su `openspec/config.yaml` fija una ronda del revisor por cambio, y manda sobre
  la tabla.

## Criterios de aceptación

- [ ] La tabla de «Cuántas rondas merece esto» tiene cuatro filas —dominio 2, interfaz 3,
      transversal 4, prosa 2— con el criterio de cada una, la regla «si encajan dos, el de más
      rondas», y dice que presupuesta las rondas del revisor. La tabla anterior no está.
- [ ] `docs/FLUJO.md`, paso 1, y `commands/kit-ciclo.md`, acción `propone`, piden la línea
      `- Tipo:` en el `proposal.md`.
- [ ] `commands/kit-revisa.md` pide el presupuesto del tipo y dice qué hacer si falta el tipo.
- [ ] `plantillas/openspec-config.yaml.ejemplo` tiene la regla de `proposal` que pide la línea.
- [ ] `bash scripts/verifica-rodaja.sh` pasa con cuatro casos nuevos: «con tipo y sin
      presupuesto, dice la cifra del tipo», «un tipo que no está en la tabla lo dice y no sugiere
      nada», «en la ronda 1, un presupuesto distinto del de su tipo se dice» y «la ronda 2 no lo
      repite».
- [ ] `/kit-estado` sobre un cambio con `- Tipo: interfaz` y sin presupuesto dice el tipo y las 3
      rondas de la tabla; sobre uno `- Tipo: transversal` con 2 rondas, dice ronda N de 2 y que la
      tabla da 4. `git status --porcelain` no cambia.
- [ ] `docs/PIEZAS.md` describe la lectura del tipo en `rodaja.sh` y `estado.sh`, con su límite.
- [ ] `/kit-verifica` del kit en verde: shellcheck, `claude plugin validate --strict .`,
      `scripts/autocomprueba.sh` y los bancos.

## Cómo se prueba en el kit

- **Banco** (`scripts/verifica-rodaja.sh`, sección de las rondas del revisor): los cuatro casos de
  arriba, cada uno con su repositorio de `ronda_repo` y un `proposal.md` con `- Tipo:`. Leen la
  tabla del `docs/FLUJO.md` real del kit, así que si alguien cambia su forma el banco se pone en
  rojo antes de publicar. Nacen del fallo medido en ValetLavanderia: 42 de 55 cambios declararon
  2 rondas fuera cual fuera su tipo, y 12 lo superaron.
- **`estado.sh` no tiene banco** (lo declara su cabecera). Lo que decide su línea —leer el tipo y la
  cifra— vive en `lib-kit.sh` y lo prueba el banco de `rodaja.sh`. Su salida se comprueba a mano,
  con el criterio de arriba.
- **Sin eval**: elegir el tipo es juicio de quien propone, y lo valida el owner al aprobar. Un eval
  mediría la redacción del criterio, que es prosa.
- **Lo que es prosa** (`FLUJO.md`, `kit-revisa.md`, `kit-ciclo.md`, la plantilla) no tiene banco ni
  eval. Mecánico: `grep` de las cuatro filas y de `- Tipo:` en cada fichero, `claude plugin
  validate --strict .` y `bash scripts/autocomprueba.sh`.
- Toca `scripts/`, así que pasa una ronda de juez, ceñida a la salida del banco.

## Decisiones del owner

Decisión del owner (2026-12-09): sí a cada una de las propuestas de abajo, tal como están escritas.

1. **¿Las cifras se quedan en 2, 3 y 4?** Propuesta: sí. Son el percentil 75 medido de cada tipo.
   Subir interfaz a 4 solo salvaría clientes-2 y clientes-3, cuyo alcance cambió en tu prueba.
2. **Prosa: no hay datos** (un cambio, una ronda). Propuesta: mantener la fila de hoy, «2, y
   prepárate para parar».
3. **Sin línea de presupuesto, ¿el kit usa la del tipo o solo la sugiere?** Propuesta: sugerirla.
   Usarla haría de la línea algo opcional y daría dos formas de declarar lo mismo.
4. **¿Presupuesto por cambio o por trozo?** pedidos-2b se revisó en cuatro trozos y declaró 6.
   Propuesta: por cambio, como hoy. Un cambio que necesita cuatro revisiones separadas es candidato
   a partirse.
5. **Un solo fichero de `foundation` lo hace transversal** (pedidos-2d tocó la estrategia de las
   hojas). Propuesta: sí. Quien revisa un cambio de navegación tiene que mirar todas las pantallas.

## Impact

- `docs/FLUJO.md`, `docs/PIEZAS.md`, `commands/kit-revisa.md`, `commands/kit-ciclo.md`,
  `plantillas/openspec-config.yaml.ejemplo`, `scripts/lib-kit.sh`, `scripts/rodaja.sh`,
  `scripts/estado.sh`, `scripts/verifica-rodaja.sh`.
- Los acuerdos existentes siguen valiendo: sin `- Tipo:`, `rodaja.sh` y `/kit-estado` se comportan
  como hoy.
- Un proyecto ya preparado recibe la tabla y las instrucciones con la versión del kit. La regla de
  su `openspec/config.yaml` la añade a mano quien quiera que llegue a un `openspec-propose` suelto.

- Aprobado por el owner: 2026-12-09
