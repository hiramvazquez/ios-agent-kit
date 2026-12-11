## MODIFIED Requirements

### Requirement: Cada PRD resuelto se audita antes de seguir

Cada línea `- Auditado: AAAA-MM-DD · N hallazgos, A altos, M medias, E etiquetadas` de un PRD es una
ronda de su auditoría. `ciclo.sh` SHALL dar `audita` con los PRDs resueltos que no lleven ninguna,
o que tengan archivado un cambio con `- Corrige: ronda R` de su última ronda, con el área abierta y
si el tope lo deja. SHALL decir la ronda que empieza para cada uno. Va tras un cambio en curso y la
revisión del árbol, antes de proponer o aplicar nada. Una sola auditoría SHALL cubrirlos a todos.

#### Scenario: Un PRD recién resuelto

- **WHEN** el último cambio de `PRD1.md` está archivado, `PRD1.md` no lleva `- Auditado:` y
  `PRD2.md` no tiene cambio
- **THEN** la primera línea de `ciclo.sh` es `audita docs/prd/PRD1.md`

#### Scenario: Dos resueltos sin auditar

- **WHEN** `PRD1.md` y `PRD2.md` están resueltos y ninguno lleva `- Auditado:`
- **THEN** una sola acción `audita` nombra los dos

#### Scenario: Un cambio a medias

- **WHEN** hay un cambio en curso y un PRD resuelto sin auditar
- **THEN** la primera línea es `aplica` ese cambio

#### Scenario: Un arreglo archivado pide la ronda siguiente

- **WHEN** `PRD1.md` lleva una ronda con medias, su cambio con `- Corrige: ronda 1` está archivado y
  `PRD2.md` no tiene cambio
- **THEN** la primera línea es `audita docs/prd/PRD1.md`
- **AND** la salida dice `ronda 2 de docs/prd/PRD1.md`, sin `con tope`

### Requirement: Un hallazgo alto espera al owner

Con algún hallazgo alto en la última ronda de un PRD, esté resuelto o no, `ciclo.sh` SHALL dar
`espera-auditoría <prd>` hasta que el PRD lleve `- Auditoría vista por el owner: AAAA-MM-DD`
debajo de esa ronda, y mientras tanto NO SHALL proponer ni aplicar nada. Con cero altos SHALL
seguir, también con medias, etiquetadas o no: el arreglo de una MEDIA espera su aprobación como
cualquier cambio.

#### Scenario: Dos altos sin ver

- **WHEN** `PRD1.md` lleva `- Auditado: 2026-11-30 · 3 hallazgos, 2 altos` y no la línea del owner
- **THEN** la primera línea es `espera-auditoría docs/prd/PRD1.md`

#### Scenario: Vista por el owner

- **WHEN** además lleva `- Auditoría vista por el owner: 2026-11-30`
- **THEN** el ciclo sigue con lo siguiente

#### Scenario: Los altos de una ronda nueva

- **WHEN** `PRD1.md` lleva una ronda con un alto, la línea del owner, y debajo una segunda ronda con
  un alto
- **THEN** la primera línea es `espera-auditoría docs/prd/PRD1.md`

#### Scenario: Con su arreglo ya propuesto

- **WHEN** `PRD1.md` lleva una ronda con un alto sin la línea del owner, y su cambio con
  `- Corrige: ronda 1` está propuesto sin aprobar
- **THEN** la primera línea es `espera-auditoría docs/prd/PRD1.md`

#### Scenario: Medias sin altos

- **WHEN** `PRD1.md` lleva una ronda con `0 altos, 2 medias, 1 etiquetadas`, su arreglo espera
  aprobación y `PRD2.md` no tiene cambio
- **THEN** la primera línea es `propone docs/prd/PRD2.md`

## ADDED Requirements

### Requirement: Los arreglos de una auditoría son cambios de su PRD

En el paso `audita`, `/kit-ciclo` SHALL proponer lo que abre cambio como cambios con
`- PRD: <prd>` y `- Corrige: ronda <n>`, sin aprobarlos ni aplicarlos, y NO SHALL escribir un PRD de
corrección. SHALL escribir, en este orden: la bitácora, `openspec/deuda.md`, los arreglos y, por
último, `- Auditado:` en cada PRD, con las cuatro cifras de la línea `AUDITORÍA:`. Mientras un
arreglo esté activo, su PRD no está resuelto.

#### Scenario: Una MEDIA reproducida en la ronda 1

- **WHEN** la auditoría de `PRD1.md` da una MEDIA reproducida
- **THEN** hay un cambio activo con `- PRD: docs/prd/PRD1.md` y `- Corrige: ronda 1`
- **AND** la carpeta de PRDs no tiene ningún fichero nuevo

#### Scenario: Lo que depende de un PRD con un arreglo activo

- **WHEN** `PRD3` declara `Depende de: docs/prd/PRD1.md`, el arreglo de `PRD1` está activo y el
  cambio de `PRD3` está aprobado
- **THEN** `ciclo.sh` no da `aplica` sobre el de `PRD3`

### Requirement: Una auditoría cortada con algún arreglo propuesto se cierra, no se repite

Si un cambio de un PRD lleva `- Corrige: ronda <n>` con `n` mayor que el número de rondas que el
PRD tiene escritas, `ciclo.sh` SHALL dar `cierra-auditoría <prd>…`, con `ronda <n> de <prd>` debajo,
antes que `audita` y que `espera-auditoría`. `/kit-ciclo` NO SHALL repetir esa auditoría: SHALL
proponer los arreglos que falten de la entrada `audita` de la bitácora y escribir `- Auditado:`,
con sus cifras, en cada PRD que nombra esa entrada. Sin la entrada, o sin sus cuatro cifras, SHALL
parar y decírselo al owner. Decisión del owner (2026-12-11): en el paso `audita`, el `- Auditado:`
del PRD de los arreglos SHALL escribirse el último, y `cierra-auditoría` SHALL saltarse el PRD cuya
última `- Auditado:` ya es la de esa auditoría, con su fecha y sus cifras.

#### Scenario: Corte entre los arreglos y `- Auditado:`

- **WHEN** `PRD1.md` está resuelto y sin rondas, tiene un arreglo activo sin aprobar con
  `- Corrige: ronda 1`, y `PRD2.md` tiene un cambio aprobado sin empezar
- **THEN** la primera línea de `ciclo.sh` es `cierra-auditoría docs/prd/PRD1.md`

#### Scenario: Con la ronda escrita, el ALTA para la serie

- **WHEN** en ese mismo repositorio `PRD1.md` gana `- Auditado:` con 1 alto
- **THEN** la primera línea de `ciclo.sh` es `espera-auditoría docs/prd/PRD1.md`

### Requirement: Con varios PRDs, el arreglo es del de la ronda más baja

Si una auditoría cubre varios PRDs, el tope SHALL valer solo si todos van `con tope`, y los
arreglos SHALL ser del PRD con la ronda más baja, o del primero que nombra `audita` si empatan.
Todos SHALL ganar su `- Auditado:` con las mismas cifras.

#### Scenario: Dos PRDs en rondas distintas

- **WHEN** `ciclo.sh` da `audita` con `PRD1.md` en su ronda 4 `con tope` y `PRD2.md` en su ronda 1,
  y la auditoría da una MEDIA reproducida sin etiqueta
- **THEN** hay un cambio activo con `- PRD: docs/prd/PRD2.md` y `- Corrige: ronda 1`
- **AND** los dos PRDs ganan su `- Auditado:` con las mismas cifras

### Requirement: Dos rondas limpias cierran el área

Una ronda es limpia si su línea dice `0 altos` y `0 medias`. Con sus dos últimas rondas limpias, el
área de un PRD SHALL quedar cerrada, y un arreglo archivado después NO SHALL pedir otra ronda. Una
ronda limpia NO SHALL pedir otra por sí sola. Una línea cuyos altos o medias no se leen NO SHALL
contar como limpia.

#### Scenario: Una ronda limpia no pide otra

- **WHEN** la última ronda de `PRD1.md` es limpia, ningún arreglo suyo la corrige y `PRD2.md` no
  tiene cambio
- **THEN** la primera línea es `propone docs/prd/PRD2.md`

#### Scenario: Una limpia y un arreglo

- **WHEN** la única ronda de `PRD1.md` es limpia y un cambio suyo con `- Corrige: ronda 1` está
  archivado
- **THEN** la primera línea es `audita docs/prd/PRD1.md`

#### Scenario: Área cerrada

- **WHEN** las dos últimas rondas de `PRD1.md` son limpias, un cambio suyo con `- Corrige:` de la
  última está archivado y `PRD2.md` no tiene cambio
- **THEN** la primera línea es `propone docs/prd/PRD2.md`

#### Scenario: Medias que no se leen

- **WHEN** las dos rondas de `PRD1.md` dicen `0 altos` sin medias y un cambio suyo con
  `- Corrige: ronda 2` está archivado
- **THEN** la primera línea es `audita docs/prd/PRD1.md`

### Requirement: Desde la tercera ronda, solo lo alto o lo etiquetado pide otra ronda

Desde la tercera ronda de un PRD, `ciclo.sh` SHALL escribir `con tope` junto a la ronda, y el
arreglo archivado de esa ronda SHALL pedir la siguiente solo si su línea dice algún alto o alguna
etiquetada. Si no, NO SHALL dar `audita` por ese arreglo, aunque el área esté abierta. Una línea
cuyos altos o etiquetadas no se leen SHALL contar como con ellos. Por debajo de la tercera ronda,
las etiquetadas NO SHALL cambiar nada.

#### Scenario: Una limpia tras rondas con medias

- **WHEN** las rondas 1 a 4 de `PRD1.md` traen medias, la 5 dice `0 altos, 0 medias, 0 etiquetadas`,
  un cambio suyo con `- Corrige: ronda 5` está archivado y `PRD2.md` no tiene cambio
- **THEN** la primera línea es `propone docs/prd/PRD2.md`

#### Scenario: Medias sin etiqueta en la tercera

- **WHEN** la ronda 3 de `PRD1.md` dice `0 altos, 2 medias, 0 etiquetadas`, un cambio suyo con
  `- Corrige: ronda 3` está archivado y `PRD2.md` no tiene cambio
- **THEN** la primera línea es `propone docs/prd/PRD2.md`

#### Scenario: Una etiquetada en la tercera

- **WHEN** la ronda 3 de `PRD1.md` dice `0 altos, 2 medias, 1 etiquetadas` y un cambio suyo con
  `- Corrige: ronda 3` está archivado
- **THEN** la primera línea es `audita docs/prd/PRD1.md`
- **AND** la salida dice `ronda 4 de docs/prd/PRD1.md · con tope`

#### Scenario: Un alto en la cuarta

- **WHEN** la ronda 4 de `PRD1.md` dice `1 altos, 0 medias, 0 etiquetadas`, lleva debajo la línea
  del owner y un cambio suyo con `- Corrige: ronda 4` está archivado
- **THEN** la primera línea es `audita docs/prd/PRD1.md`
- **AND** la salida dice `ronda 5 de docs/prd/PRD1.md · con tope`

#### Scenario: Por debajo del tope

- **WHEN** las rondas 1 y 2 de `PRD1.md` dicen `0 altos, 2 medias, 0 etiquetadas` y un cambio suyo
  con `- Corrige: ronda 2` está archivado
- **THEN** la primera línea es `audita docs/prd/PRD1.md`
- **AND** la salida dice `ronda 3 de docs/prd/PRD1.md · con tope`

#### Scenario: Etiquetadas que no se leen

- **WHEN** la ronda 3 de `PRD1.md` dice `0 altos, 2 medias` sin etiquetadas y un cambio suyo con
  `- Corrige: ronda 3` está archivado
- **THEN** la primera línea es `audita docs/prd/PRD1.md`
