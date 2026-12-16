## ADDED Requirements

### Requirement: Un PRD dice si tiene pantallas

Un PRD SHALL decir si tiene pantallas con una línea propia `Pantallas: <nombre>[, <nombre>…]` o
`Pantallas: ninguna`, que puede llevar `- ` delante, como `Depende de:`. Si `kit.conf` declara
`DESIGN_SYSTEM`, un PRD sin esa línea SHALL NOT proponerse, y `ciclo.sh` SHALL decir que le falta.
Sin `DESIGN_SYSTEM`, un PRD sin la línea SHALL contar como sin pantallas y proponerse como hasta
ahora.

Decisión del owner (2026-12-16), tras la ronda 1 del revisor: una línea `Pantallas:` que no nombra
ninguna pantalla ni dice `ninguna` SHALL contar como que falta.

#### Scenario: Con design system declarado, un PRD sin la línea

- **WHEN** `kit.conf` dice `DESIGN_SYSTEM="docs/prd/01-design-system.md"` y `PRD2.md` no lleva
  `Pantallas:` ni tiene cambio
- **THEN** `ciclo.sh` no da `propone docs/prd/PRD2.md`
- **AND** su salida dice que a `PRD2.md` le falta la línea `Pantallas:`

#### Scenario: Sin design system declarado

- **WHEN** `kit.conf` no declara `DESIGN_SYSTEM` y `PRD1.md` no lleva `Pantallas:` ni tiene cambio
- **THEN** `ciclo.sh` da `propone docs/prd/PRD1.md`

#### Scenario: Una línea `Pantallas:` vacía

- **WHEN** `kit.conf` declara `DESIGN_SYSTEM` y `PRD1.md` lleva `Pantallas:` sin nada detrás
- **THEN** `ciclo.sh` no da `propone docs/prd/PRD1.md`
- **AND** su salida dice que a `PRD1.md` le falta la línea `Pantallas:`

### Requirement: Cada pantalla lleva su maqueta en cinco estados

Por cada pantalla de su línea `Pantallas:`, un PRD SHALL llevar una línea
`- Maqueta: <pantalla> · <estado> · <ruta>` para cada estado obligatorio: `con datos`, `vacío`,
`cargando`, `error` y `teclado`. La ruta SHALL ir desde la raíz del repositorio y nombrar un `.png`
que exista. En lugar de la ruta, un estado SHALL poder decir `no aplica: <motivo>`, con motivo,
salvo `con datos`, que SHALL llevar siempre su maqueta. Un estado que no sea uno de los cinco SHALL
llevar ruta.

#### Scenario: Todos los estados, en disco o con motivo

- **WHEN** `PRD1.md` lleva `Pantallas: Pedido`, las maquetas de `con datos`, `vacío` y `teclado`
  existen y `cargando` y `error` dicen `no aplica: <motivo>`
- **THEN** `ciclo.sh` da `propone docs/prd/PRD1.md`

#### Scenario: Una ruta que no existe

- **WHEN** la línea de `con datos` de `PRD1.md` nombra un `.png` que no está en disco
- **THEN** `ciclo.sh` no da `propone docs/prd/PRD1.md`
- **AND** su salida nombra esa ruta como que no está

#### Scenario: «con datos» no admite «no aplica»

- **WHEN** la línea de `con datos` de `PRD1.md` dice `no aplica: <motivo>`
- **THEN** `ciclo.sh` no da `propone docs/prd/PRD1.md`

#### Scenario: Un «no aplica» sin motivo

- **WHEN** la línea de `error` de `PRD1.md` dice `no aplica:` y nada más
- **THEN** `ciclo.sh` no da `propone docs/prd/PRD1.md`

### Requirement: Un PRD al que le falta su maqueta espera, sin frenar a los demás

Mientras le falte algo de su maqueta, un PRD SHALL NOT proponerse, y `ciclo.sh` SHALL nombrar
debajo lo que falta, por pantalla y estado: la línea, o la ruta que no existe. SHALL NOT frenar a
los demás: se propone el siguiente que esté listo y se aplican los aprobados. Sin ningún cambio que
aplicar ni ninguno sin aprobar, y con algún PRD esperando su maqueta, la primera línea SHALL ser
`espera-maqueta <prd>…`, con esos PRDs separados por espacios.

Decisión del owner (2026-12-16): `espera-owner`, que se archivó después de escribir este requisito,
va antes: con algún cambio que espere al owner, la primera línea SHALL ser `espera-owner`, y los
PRDs que esperan su maqueta salen debajo. El orden queda `espera-aprobación` → `espera-owner` →
`espera-maqueta` → `terminado`.

#### Scenario: Falta la maqueta de un estado

- **WHEN** `PRD1.md` lleva `Pantallas: Pedido` y las líneas de `con datos`, `cargando`, `error` y
  `teclado`, pero no la de `vacío`, y es el único PRD
- **THEN** la primera línea de `ciclo.sh` es `espera-maqueta docs/prd/PRD1.md`
- **AND** su salida nombra `Pedido · vacío`

#### Scenario: El que espera no frena al siguiente

- **WHEN** `PRD1.md` espera su maqueta y `PRD2.md` no tiene cambio y no tiene pantallas
- **THEN** `ciclo.sh` da `propone docs/prd/PRD2.md`

#### Scenario: Nada más que hacer

- **WHEN** los demás PRDs están archivados y auditados sin altos, y `PRD3.md` espera su maqueta
- **THEN** la primera línea de `ciclo.sh` es `espera-maqueta docs/prd/PRD3.md`, no `terminado`

#### Scenario: Un cambio espera al owner y un PRD su maqueta

- **WHEN** el único cambio que queda solo espera una prueba del owner, y `PRD3.md` espera su
  maqueta
- **THEN** la primera línea de `ciclo.sh` es `espera-owner` con ese cambio
- **AND** su salida lista `PRD3.md` en «esperan maqueta:»

### Requirement: El PRD del design system trae su maqueta

`DESIGN_SYSTEM`, en `kit.conf`, SHALL nombrar el PRD del design system, o varios separados por
espacios. Cada uno SHALL NOT proponerse sin al menos una línea `- Maqueta:` con una ruta que
exista: la maqueta de la que salen sus valores. Un PRD con pantallas, sin `DESIGN_SYSTEM`
declarado, SHALL NOT proponerse, y `ciclo.sh` SHALL decir que falta declararlo.

#### Scenario: El PRD del design system sin maqueta

- **WHEN** `DESIGN_SYSTEM` nombra `docs/prd/01-design-system.md`, sin cambio y sin ninguna línea
  `- Maqueta:`
- **THEN** `ciclo.sh` no da `propone docs/prd/01-design-system.md`
- **AND** su salida dice que el PRD del design system no cita ninguna maqueta

#### Scenario: Pantallas sin design system declarado

- **WHEN** `kit.conf` no declara `DESIGN_SYSTEM` y `PRD1.md` lleva `Pantallas: Pedido` con sus
  cinco estados
- **THEN** `ciclo.sh` no da `propone docs/prd/PRD1.md`
- **AND** su salida dice que falta `DESIGN_SYSTEM` en `kit.conf`

### Requirement: Una pantalla no se aplica antes que el design system

Un PRD con pantallas que no sea uno de los de `DESIGN_SYSTEM` SHALL NOT aplicarse hasta que todos
ellos estén resueltos, igual que con un `Depende de:`, y SHALL salir en «bloqueados» esperándolos.
Una ruta de `DESIGN_SYSTEM` que no es un PRD de la carpeta `PRDS` SHALL contar como resuelta si el
fichero existe: es un design system hecho fuera de la serie.

Decisión del owner (2026-12-16), tras la ronda 1 del revisor: por cada ruta de `DESIGN_SYSTEM` que
no existe, `ciclo.sh` SHALL avisar con `⚠` debajo de la acción, sin cambiarla. Si es una errata, el
PRD del design system no se reconoce, y sin aviso se propondría sin su maqueta.

Decisión del owner (2026-12-16), tras la ronda 2 del revisor: si una ruta es de la carpeta `PRDS` se
decide por su texto, aunque el disco la encuentre con otras mayúsculas: una que es, por su texto, un
`.md` del primer nivel de `PRDS` SHALL resolverse por sus cambios, y si no es, tal cual, uno de sus
PRDs, SHALL avisarse como una que no existe. Una ruta de fuera que no es un fichero, como una carpeta,
SHALL avisarse también.

Decisión del owner (2026-12-16), tras la ronda 3 del revisor: si una ruta es de la carpeta `PRDS` se
decide sin distinguir mayúsculas, también en la carpeta y en la extensión, y el «tal cual» lo decide
la lista exacta de PRDs. Una ruta absoluta, o con `./` en medio, queda como límite declarado: cuenta
como un design system de fuera.

#### Scenario: Una pantalla antes que el design system

- **WHEN** el cambio de `PRD2.md`, con pantallas y sus maquetas, está aprobado, y el del PRD del
  design system no está archivado
- **THEN** `ciclo.sh` no da `aplica` sobre el de `PRD2.md`
- **AND** lo lista en «bloqueados» con `espera a: docs/prd/01-design-system.md`

#### Scenario: Una ruta del design system que no existe

- **WHEN** `DESIGN_SYSTEM` nombra `docs/prd/03-design-sistem.md`, que no existe
- **THEN** la salida de `ciclo.sh` avisa con `⚠` de que esa ruta no existe

#### Scenario: Una ruta del design system con otras mayúsculas

- **WHEN** `DESIGN_SYSTEM` nombra `docs/prd/03-Design-System.md`, el PRD es
  `docs/prd/03-design-system.md` sin archivar, y el cambio de `PRD2.md`, con pantallas, está aprobado
- **THEN** `ciclo.sh` no da `aplica` sobre el de `PRD2.md`
- **AND** su salida avisa con `⚠` de esa ruta

#### Scenario: Un design system hecho fuera de la serie

- **WHEN** `DESIGN_SYSTEM` nombra `docs/DESIGN-SYSTEM.md`, que existe y no está en `PRDS`, y el
  cambio de `PRD2.md`, con pantallas, está aprobado
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD2.md`

### Requirement: La propuesta lleva las maquetas de sus pantallas

Al proponer un PRD con pantallas, `/kit-ciclo` SHALL copiar a la propuesta las líneas
`- Maqueta:` de las pantallas del cambio, también las de «no aplica», y SHALL escribir un criterio
por cada una con maqueta. SHALL NOT dibujar una maqueta ni escribir en un PRD una `- Maqueta:` o un
«no aplica»: los escribe el owner, o el agente si el owner se lo pide nombrando el PRD.

**Límite declarado.** Es una instrucción de `/kit-ciclo`: ningún script mira la propuesta.

#### Scenario: Un PRD con pantallas, propuesto

- **WHEN** `/kit-ciclo` da `propone` sobre un PRD con `Pantallas: Pedido`
- **THEN** el `proposal.md` del cambio lleva las líneas `- Maqueta:` de `Pedido`
- **AND** un criterio por cada estado de `Pedido` que tiene maqueta

### Requirement: Hay una plantilla de PRD

`plantillas/prd.md.ejemplo` SHALL traer la forma de un PRD (por qué, qué se quiere, fuera de
alcance, criterios de aceptación y cómo) con las marcas que lee el ciclo: `Depende de:`,
`Pantallas:` y una línea `- Maqueta:` por cada estado obligatorio, una de ellas con «no aplica». Y
SHALL decir qué lleva el PRD del design system. `plantillas/kit.conf.ejemplo` SHALL traer
`DESIGN_SYSTEM`, comentado, junto a `PRDS`.

#### Scenario: La plantilla, tal cual

- **WHEN** se busca `^Pantallas:` y `^- Maqueta:` en `plantillas/prd.md.ejemplo`
- **THEN** aparece una línea `Pantallas:` y cinco `- Maqueta:`, una por estado obligatorio

## MODIFIED Requirements

### Requirement: La serie deja bitácora

Cada paso de `/kit-ciclo` SHALL añadir una entrada a `openspec/ciclo.md`, con la fecha, el PRD,
el cambio, la acción y su resultado. Si los hay, SHALL añadir también las rondas y el motivo del
aparcado. La entrada SHALL ir en el commit del paso, sin su sha: ese commit es el que la trae.
Sin nada pendiente —ningún cambio por aplicar, ningún PRD resuelto por auditar ni con una
auditoría que espere al owner, y ninguno que espere su maqueta—, `ciclo.sh` SHALL dar `terminado`
con la lista de aparcados.

#### Scenario: Un PRD resuelto

- **WHEN** un paso `aplica` termina archivando y commiteando el cambio
- **THEN** la bitácora gana una entrada con el PRD, el cambio y las rondas del revisor y del juez
- **AND** esa entrada va en el commit que archiva el cambio

#### Scenario: Nada pendiente

- **WHEN** todos los PRDs tienen su cambio archivado o aparcado, y los resueltos llevan
  `- Auditado:` sin altos o con la línea del owner
- **THEN** `ciclo.sh` da `terminado` y lista los aparcados
