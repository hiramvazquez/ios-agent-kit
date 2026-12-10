## MODIFIED Requirements

### Requirement: El kit dice lo que cuesta juzgar, y presupuesta las rondas

La documentación del kit SHALL decir cuántas rondas de juicio presupuestar y qué orden de
magnitud cuesta una, por separado de lo que cuesta tener el kit instalado.

1. `docs/FLUJO.md` SHALL llevar una tabla de rondas del revisor presupuestadas, al lado de la que
   decide qué artefactos escribir. El tope del juez NO SHALL decidirse en ella: vive en
   `agents/aceptacion.md`.
2. La tabla SHALL decidir por el **tipo del cambio** y NO por su tamaño. Los tipos SHALL ser
   cuatro, cada uno con su criterio escrito en la tabla: **transversal** (cambia algo de lo que
   dependen todas las pantallas o todos los módulos —navegación, cáscara, contenedor o raíz de
   composición, la base común, las reglas de módulos, el build—, o rehace a la vez pantallas de
   varias features), 4 rondas; **interfaz** (cambia lo que se ve o cómo se usa una pantalla o el
   design system, aunque traiga su lógica y sus datos), 3; **dominio** (reglas de negocio, datos,
   sincronización o servidor, sin que ninguna pantalla cambie de aspecto ni de navegación), 2; y
   **prosa** (no toca código), 2, y prepárate para parar. Si encajan dos, SHALL mandar el de más
   rondas.
3. SHALL decir qué pasa al agotar el presupuesto: se para y decide el owner, que puede pagar otra
   ronda, partir el cambio, o **archivar con un DEVUELTO que no sea del producto, dejando la deuda
   escrita en el acuerdo**. Un DEVUELTO del producto —una pieza que no hace lo acordado— y un
   ACUERDO-ROTO NO SHALL archivarse.
4. El coste de una ronda SHALL decirse como orden de magnitud respecto a cargar el prompt del
   agente, sin cifras: las que hubo no se podían recomprobar. Lo que sí se puede medir —lo que
   ocupa cada pieza cargada— SHALL remitirse al comando que lo da.

**Límite declarado.** No hay contador de tokens. Las rondas del revisor las cuenta el kit contra
el presupuesto declarado (requisito «El kit cuenta las rondas del revisor contra su
presupuesto»); el presupuesto lo sigue decidiendo quien orquesta, con la cifra del tipo que el
owner aprobó en la propuesta. Las cifras salen de un solo proyecto, ValetLavanderia, medido el
2026-12-09.

#### Scenario: Alguien va a abrir un cambio y no sabe cuántas vueltas pagará

- **WHEN** consulta `docs/FLUJO.md` antes de empezar
- **THEN** encuentra cuántas rondas del revisor presupuestar según el tipo del cambio, y el
  criterio de cada tipo
- **AND** encuentra qué hacer cuando se agoten

#### Scenario: Alguien quiere saber qué cuesta juzgar

- **WHEN** consulta el coste en `docs/PIEZAS.md`
- **THEN** distingue lo que cuesta tener el kit puesto de lo que cuesta una ronda de juicio
- **AND** encuentra el orden de magnitud de una ronda y el comando que mide lo demás

#### Scenario: Un cambio grande y uno pequeño

- **WHEN** se presupuestan las rondas de un cambio de muchos ficheros y las de uno de un solo
  fichero, y los dos son del mismo tipo
- **THEN** el presupuesto no se decide por el tamaño

#### Scenario: Un cambio que toca la navegación y una pantalla

- **WHEN** un cambio rehace una pantalla y además cambia la navegación de la base común
- **THEN** es transversal, y la tabla le da 4 rondas

#### Scenario: Se agota el presupuesto y lo que queda no es del producto

- **WHEN** se agota el presupuesto y el juez devuelve el cambio solo por prosa
- **THEN** el owner puede archivarlo
- **AND** la deuda queda escrita en el acuerdo

#### Scenario: Se agota el presupuesto y el producto no cumple

- **WHEN** se agota el presupuesto y el juez devuelve el cambio porque una pieza no hace lo
  acordado, o dice ACUERDO-ROTO
- **THEN** el cambio no se archiva

## ADDED Requirements

### Requirement: El tipo del cambio se declara en su propuesta

El `proposal.md` SHALL llevar, en una línea propia, `- Tipo: <tipo>`, con uno de los cuatro tipos
de la tabla. SHALL escribirla quien propone, al proponer, para que el owner la apruebe con el resto
del acuerdo. Si un cambio llega a su primera ronda sin ella, quien orquesta SHALL decidirla con el
criterio de la tabla, escribirla y decírsela al owner antes de esa ronda. La línea de presupuesto
SHALL llevar la cifra de ese tipo, salvo decisión del owner.

#### Scenario: Una propuesta en ciclo

- **WHEN** `/kit-ciclo` propone un PRD que añade una pantalla con su lógica
- **THEN** el `proposal.md` lleva `- PRD:` y `- Tipo: interfaz`

#### Scenario: Un cambio sin tipo llega a su primera ronda

- **WHEN** quien orquesta va a declarar el presupuesto de un cambio cuyo `proposal.md` no lleva
  `- Tipo:`
- **THEN** decide el tipo con el criterio de la tabla, lo escribe y se lo dice al owner
- **AND** declara el presupuesto con la cifra de ese tipo

### Requirement: Sin presupuesto, el kit dice la cifra del tipo

`rodaja.sh --revisada` SHALL leer el tipo del `proposal.md` y su cifra de la tabla de
`docs/FLUJO.md` del kit, sin copiarla. Sin línea de presupuesto SHALL seguir diciéndolo, y SHALL
añadir la cifra del tipo y la línea que hay que escribir, sin contar contra ella. Un tipo que no
está en la tabla SHALL decirse, sin sugerir cifra.

**Límite declarado.** Si la tabla cambia de forma, la sugerencia calla; el banco, que lee la tabla
real, lo pone en rojo antes de publicar.

#### Scenario: Con tipo y sin presupuesto

- **WHEN** se marca la ronda 1 de un cambio con `- Tipo: interfaz` y sin línea de presupuesto
- **THEN** la ronda se anota
- **AND** la salida dice que no hay presupuesto declarado, que su tipo da 3 rondas y cómo
  escribirlo
- **AND** el acuerdo no gana ninguna línea de presupuesto

#### Scenario: Un tipo que no está en la tabla

- **WHEN** se marca una ronda de un cambio con `- Tipo: otro` y sin presupuesto
- **THEN** la salida dice que no hay presupuesto declarado y que ese tipo no está en la tabla
- **AND** no sugiere ninguna cifra

#### Scenario: Un acuerdo sin tipo

- **WHEN** se marca una ronda de un cambio sin línea `- Tipo:`
- **THEN** la salida es la de antes de este requisito

### Requirement: En la ronda 1, el kit dice si el presupuesto no es el de su tipo

Al anotar la ronda 1, `rodaja.sh --revisada` SHALL decir si el presupuesto declarado no es la
cifra de su tipo. NO SHALL bloquear, mover la marca de otra forma ni repetirlo en las rondas
siguientes: a partir de ahí, un presupuesto distinto suele ser decisión del owner.

#### Scenario: Un presupuesto que no es el de su tipo

- **WHEN** se marca la ronda 1 de un cambio con `- Tipo: transversal` y
  `- Presupuesto del revisor: 2 rondas`
- **THEN** la salida dice ronda 1 de 2
- **AND** dice que su tipo da 4

#### Scenario: La ronda 2 no lo repite

- **WHEN** se marca la ronda 2 de ese mismo cambio
- **THEN** la salida dice ronda 2 de 2 y no habla de su tipo
