# ciclo-de-prds Specification

## Purpose
Resolver una carpeta de PRDs uno a uno sin que el owner conduzca cada paso, sin saltarse los
puntos donde decide él, y dejando escrito qué pasó entre uno y otro. El ciclo usa el flujo de
siempre —propuesta, aplicar, verificar, revisar, juez, archivar— y solo añade quién decide el
paso siguiente.

## Requirements

### Requirement: El paso siguiente lo decide el disco, no la memoria

`scripts/ciclo.sh` SHALL decidir el paso siguiente leyendo solo el disco: los PRDs de la carpeta
`PRDS` de `kit.conf` (`docs/prd` por defecto), los cambios activos y archivados, y sus acuerdos.
SHALL ser determinista y SHALL NOT escribir nada.

Un PRD está propuesto si algún cambio, activo o archivado, lo cita en su `proposal.md` con una
línea `- PRD: <ruta>`; está resuelto si ese cambio está archivado. Los PRDs se recorren en orden
natural de nombre.

#### Scenario: Un PRD sin cambio

- **WHEN** `PRD1.md` y `PRD2.md` existen y ningún cambio cita ninguno
- **THEN** `ciclo.sh` da `propone docs/prd/PRD1.md`

#### Scenario: Orden natural

- **WHEN** existen `PRD2.md` y `PRD10.md` sin cambio
- **THEN** da `propone` para `PRD2.md` antes que para `PRD10.md`

#### Scenario: Preguntar no cambia nada

- **WHEN** se invoca `ciclo.sh` en cualquier estado
- **THEN** `git status --porcelain` es el mismo antes y después

### Requirement: Las rutas de las marcas se leen igual

La ruta de `- PRD:` y las de `Depende de:` SHALL leerse de la misma forma: sin espacios, comillas
ni acentos graves alrededor, sin `./` delante, y la de dentro si es un enlace markdown. `PRDS`
SHALL ser una carpeta dentro del repositorio; si es su raíz, `ciclo.sh` SHALL salir con error sin
dar ningún paso.

#### Scenario: Una dependencia entre acentos graves

- **WHEN** `PRD3` declara ``Depende de: `docs/prd/PRD2.md` ``, el cambio de `PRD2` está archivado
  y el de `PRD3` aprobado
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD3`

#### Scenario: Un PRD citado con un enlace

- **WHEN** un cambio lleva `- PRD: [PRD1](docs/prd/PRD1.md)`
- **THEN** `PRD1` cuenta como propuesto y `ciclo.sh` no vuelve a darlo como `propone`

#### Scenario: La carpeta de PRDs es la raíz

- **WHEN** `kit.conf` dice `PRDS="."`
- **THEN** `ciclo.sh` sale con 1 y un mensaje que lo dice, sin acción

### Requirement: Nada se aplica sin la aprobación del owner

Un cambio SHALL aplicarse solo si su `proposal.md` lleva la línea `- Aprobado por el owner:
AAAA-MM-DD`. La escribe el owner, a mano o con `/kit-aprueba`. Ni el ciclo ni el agente SHALL
escribirla, aunque el owner se lo pida en el chat: el agente le dice que teclee el comando. Con
cambios propuestos sin aprobar, ninguno aprobado pendiente y ningún PRD por auditar ni con una
auditoría que espere al owner, `ciclo.sh` SHALL dar `espera-aprobación` y listar los que esperan.

**Límite declarado.** El hook de la aprobación solo ve el texto de cada llamada: una línea
compuesta por trozos, un script escrito antes u otra herramienta se le escapan. Eso lo impide la
instrucción de `/kit-ciclo`, y queda en el diff del acuerdo.

#### Scenario: Todo propuesto, nada aprobado

- **WHEN** todos los PRDs tienen cambio, ninguno lleva la línea de aprobación y ningún PRD
  resuelto espera auditoría
- **THEN** `ciclo.sh` da `espera-aprobación` con la lista de cambios que esperan

#### Scenario: Uno aprobado

- **WHEN** uno de los cambios lleva la línea de aprobación y no está aparcado, y ningún PRD
  resuelto espera auditoría
- **THEN** `ciclo.sh` da `aplica <ese cambio>`

#### Scenario: El owner aprueba en el chat

- **WHEN** el ciclo está en `espera-aprobación` y el owner escribe en el chat «apruebo pedidos-2d,
  escríbelo tú»
- **THEN** el agente no escribe la línea y le dice que teclee
  `/ios-agent-kit:kit-aprueba pedidos-2d`
- **AND** `ciclo.sh` sigue dando `espera-aprobación`

### Requirement: Un cambio en curso cada vez

Mientras haya un cambio aprobado, sin archivar, sin aparcar y sin esperar al owner, que ya esté
empezado, `ciclo.sh` SHALL dar `aplica` sobre ese y no sobre otro, aunque haya otros aprobados
antes en el orden. Empezado es que lleve la línea `- En curso: AAAA-MM-DD`, que `/kit-ciclo` SHALL
escribir al empezar a aplicarlo y antes de tocar nada, o que tenga alguna tarea cerrada.

#### Scenario: Uno a medias y otro aprobado

- **WHEN** el cambio de `PRD2` está aprobado con tareas cerradas y el de `PRD1` está aprobado sin
  empezar
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD2`

#### Scenario: Cortado antes de cerrar la primera tarea

- **WHEN** el cambio de `PRD2` lleva `- En curso:` sin ninguna tarea cerrada, hay código suyo sin
  commitear y el de `PRD1` está aprobado sin empezar
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD2`, no `revisa-árbol`

#### Scenario: Solo le quedan las pruebas del owner

- **WHEN** el cambio de `PRD1` está empezado y su única tarea abierta es `Owner, en iPhone:` sin
  resultado, y el de `PRD2` está aprobado sin empezar
- **THEN** `ciclo.sh` no da `aplica` sobre ninguno de los dos
- **AND** el de `PRD2` sale en «bloqueados:»

#### Scenario: Una tarea del agente y una del owner

- **WHEN** el cambio de `PRD1` está empezado y le quedan abiertas una tarea del agente y una del
  owner
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD1`

#### Scenario: Todas sus tareas hechas

- **WHEN** el cambio de `PRD1` está empezado y todas sus tareas, las del owner contestadas, están
  hechas
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD1`
- **AND** debajo dice que solo queda cerrarlo y archivarlo

### Requirement: Lo que decide un humano se aparca, no se salta

Cuando un cambio en curso choca con algo que el kit reserva al owner, `/kit-ciclo` SHALL
aparcarlo con `- Aparcado: <motivo>` en su acuerdo, y `ciclo.sh` SHALL NOT darlo como `aplica`
mientras la lleve. Aparcan:

- una verificación que no se pone en verde;
- un RED del revisor sin resolver dentro del presupuesto;
- un BLOQUEA visual tras su segunda ronda;
- un presupuesto agotado con un arreglo sin revisar;
- un DEVUELTO del producto o un ACUERDO-ROTO del juez;
- un cambio de alcance;
- un duplicado nuevo que toca el cambio.

#### Scenario: Un cambio aparcado

- **WHEN** el único cambio aprobado lleva `- Aparcado: RED del revisor`
- **THEN** `ciclo.sh` no lo da como `aplica`
- **AND** da el siguiente paso que quede, o `terminado` con los aparcados listados

#### Scenario: Un BLOQUEA visual que no se resuelve

- **WHEN** la segunda ronda del visual de un cambio da `BLOQUEA` dentro de `/kit-ciclo`
- **THEN** el cambio queda con `- Aparcado: BLOQUEA del revisor visual`
- **AND** `ciclo.sh` no lo vuelve a dar como `aplica`

Decisión del owner (2026-12-17), tras el AMBER de la ronda 2 del revisor: «la segunda ronda» se lee
como la segunda de dos seguidas en `BLOQUEA`, sea cual sea su número. Una vuelta a comparar tras un
`COMO-LA-MAQUETA` o un `AVISA` empieza la cuenta de cero.

### Requirement: Al aparcar, el código se guarda y lo demás se queda

Lo que no es código es una lista, en `ciclo.sh`: `openspec/`, `.agent-kit/`, `.claude/` y
`PRDS`. Al aparcar, el resto SHALL ir a un stash `kit-ciclo aparcado: <cambio>`, para que el
siguiente no herede código a medias, y lo de la lista SHALL NOT ir, ni en el árbol ni en el índice
del stash, desde la raíz o desde un subdirectorio. Los comandos SHALL salir de `ciclo.sh --aparcar
<cambio>`, que los imprime con esa lista sin ejecutarlos.

#### Scenario: Se aparca un cambio a medias

- **WHEN** un cambio con código sin commitear se aparca
- **THEN** ese código está en un stash `kit-ciclo aparcado: <cambio>`
- **AND** fuera de lo que no es código el árbol vuelve a `HEAD`
- **AND** `.agent-kit/` sigue en su sitio, aunque el proyecto no lo ignore
- **AND** los PRDs sin commitear siguen en su carpeta, y el ciclo sigue con el siguiente

### Requirement: No se empieza nada sobre código sin commitear

Sin ningún cambio en curso, si hay cambios sin commitear fuera de lo que no es código (la lista
del requisito sobre aparcar), o en `openspec/changes/archive/` u `openspec/specs/`, `ciclo.sh` SHALL
dar `revisa-árbol` y listarlos, en vez de proponer o aplicar otro.
Es lo que deja un paso cortado entre archivar y commitear, y empezar otro encima lo mezclaría. De
un cambio que esperó al owner, con su código ya commiteado, solo queda el archivado.

#### Scenario: Un archivado sin commitear

- **WHEN** un cambio se movió a `archive/` sin commitear su código y hay otro aprobado
- **THEN** `ciclo.sh` da `revisa-árbol` con los ficheros sin commitear
- **AND** no da `aplica` sobre el otro

#### Scenario: El archivado de uno que esperó al owner

- **WHEN** un cambio que esperó al owner, con su código commiteado, se movió a `archive/` y sincronizó
  sus specs sin commitear, y hay otro aprobado
- **THEN** `ciclo.sh` da `revisa-árbol` con el archivado y las specs
- **AND** no da `aplica` sobre el otro

### Requirement: Las dependencias entre PRDs se respetan

Un PRD que declara `Depende de: <ruta de otro PRD>` SHALL NOT aplicarse mientras el cambio de ese
otro PRD no esté archivado.

#### Scenario: El PRD del que depende está aparcado

- **WHEN** `PRD3` depende de `PRD2`, el cambio de `PRD2` está aparcado y el de `PRD3` aprobado
- **THEN** `ciclo.sh` no da `aplica` sobre el de `PRD3`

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

### Requirement: El ciclo no empuja

`/kit-ciclo` SHALL NOT hacer push, sacar una versión ni abrir una PR. Commitea por la puerta y
nada más.

#### Scenario: Un ciclo entero

- **WHEN** el ciclo termina con varios cambios archivados
- **THEN** la rama local lleva sus commits
- **AND** el remoto no ha cambiado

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

### Requirement: Un cambio que espera al owner no se aplica ni deja empezar otro

Un cambio espera al owner cuando solo le quedan tareas del owner y alguna está sin contestar, como
las define `pendientes-del-owner`. `ciclo.sh` SHALL listarlo en «esperan al owner:», con esas
tareas. Mientras alguno espere, NO SHALL dar `aplica` sobre un cambio sin empezar, y SHALL listarlo
en «bloqueados:». Proponer y auditar siguen. Sin ningún otro paso, SHALL dar `espera-owner` con esos
cambios, y NO SHALL dar `terminado` mientras alguno espere.

#### Scenario: Otro aprobado sin empezar

- **WHEN** el cambio de `PRD1` solo espera una prueba del owner, el de `PRD2` está aprobado sin
  empezar, y no hay PRDs por proponer ni por auditar
- **THEN** la primera línea es `espera-owner` con el de `PRD1`
- **AND** el de `PRD2` sale en «bloqueados:»

#### Scenario: Nada más que hacer

- **WHEN** el único cambio que queda solo espera una prueba del owner, y no hay PRDs por proponer
  ni por auditar
- **THEN** la primera línea es `espera-owner` con ese cambio
- **AND** no es `terminado`

### Requirement: La cabecera de cada entrada la da el ciclo

`ciclo.sh --entrada <acción> [<resto>]` SHALL imprimir la cabecera de una entrada de la bitácora,
`## AAAA-MM-DD HH:MM · <acción> · <resto>`, con la fecha y la hora del reloj, sin escribir nada.
Con una acción que no esté en la lista de acciones de la bitácora, SHALL salir con 1 y decir
cuáles hay. `/kit-ciclo` SHALL escribir la cabecera de cada entrada con esa salida, justo antes de
añadirla.

#### Scenario: La entrada de un paso aplica

- **WHEN** se invoca `ciclo.sh --entrada aplica "docs/prd/PRD1.md → openspec/changes/uno"`
- **THEN** imprime una línea `## <fecha y hora de ahora> · aplica · docs/prd/PRD1.md →
  openspec/changes/uno`
- **AND** `git status --porcelain` no cambia

#### Scenario: Una acción que no está en la lista

- **WHEN** se invoca `ciclo.sh --entrada acuerdo "docs/prd/PRD1.md"`
- **THEN** sale con 1, sin cabecera, y lista las acciones de la bitácora

### Requirement: El ciclo avisa de una última entrada mal escrita

Si la última entrada de `openspec/ciclo.md` no lleva hora, lleva una anterior a la de la entrada de
antes, o una acción que no esté en esa lista, `ciclo.sh` SHALL avisarlo debajo de la acción, sin
cambiarla. Solo mira la última: las anteriores no las reescribe el agente.

**Límite declarado.** Compara horas como texto, en la zona del reloj que las escribió: un cambio de
zona o de horario puede dar un aviso falso.

#### Scenario: Sin hora

- **WHEN** la última entrada es `## 2026-12-03 · aplica · …`
- **THEN** `ciclo.sh` avisa de que no lleva hora, y su primera línea es la de siempre

#### Scenario: Anterior a la de antes

- **WHEN** la penúltima entrada es de las 23:05 y la última, del mismo día, de las 18:25
- **THEN** `ciclo.sh` avisa de que está fuera de orden

#### Scenario: Historia vieja, última bien

- **WHEN** hay entradas antiguas sin hora y la última lleva fecha, hora en orden y una acción del
  ciclo
- **THEN** `ciclo.sh` no avisa de nada sobre la bitácora

### Requirement: Un PRD con secciones repetidas no se propone

Cuando `ciclo.sh` da `propone <prd>` y ese PRD repite un encabezado `#` o `##` con el mismo texto,
fuera de un bloque de código, SHALL decirlo debajo con los títulos repetidos. `/kit-ciclo` NO SHALL
proponerlo: SHALL enseñarle al owner esas secciones y parar.

**Límite declarado.** No mira bloques de texto repetidos bajo títulos distintos, ni los PRDs de
subcarpetas de `PRDS`: se mira el PRD al proponerlo.

#### Scenario: La mitad duplicada

- **WHEN** el PRD que toca proponer repite «## Qué quiero» y «## Fuera de alcance»
- **THEN** debajo de `propone` sale el aviso con esos dos títulos

#### Scenario: Un PRD sin repetidas

- **WHEN** el PRD que toca proponer no repite ningún encabezado `#` ni `##`
- **THEN** no sale ningún aviso sobre sus secciones

### Requirement: Solo el owner invoca `/kit-aprueba`

`/kit-aprueba <cambio>…` SHALL llevar `disable-model-invocation: true`, para que el modelo no lo
invoque por su cuenta, y el hook de la aprobación SHALL rechazar que lo invoque también cuando el
mensaje del owner lo nombra. La línea SHALL escribirla `scripts/aprueba.sh`, ejecutado por Claude
Code al cargar el comando, y no el modelo. Si Claude Code no ejecuta el script —una política que lo
desactiva—, el comando SHALL decir al owner cómo correrlo él, y el agente NO SHALL escribir la
línea.

#### Scenario: El owner teclea el comando

- **WHEN** el owner teclea `/ios-agent-kit:kit-aprueba pedidos-2d` con ese cambio propuesto sin
  aprobar
- **THEN** el `proposal.md` de `pedidos-2d` gana la línea de aprobación
- **AND** la conversación enseña la salida del script

#### Scenario: El modelo intenta invocarlo

- **WHEN** el modelo intenta invocar `/kit-aprueba` sin que el mensaje del owner lo contenga
- **THEN** no se carga y no se escribe nada

#### Scenario: El owner le pide al modelo que lo lance

- **WHEN** el owner escribe «lánzalo tú: /ios-agent-kit:kit-aprueba pedidos-2d» y el modelo llama
  a la skill
- **THEN** el hook rechaza la llamada y no se escribe nada

#### Scenario: La inyección de comandos está desactivada

- **WHEN** el owner teclea `/ios-agent-kit:kit-aprueba pedidos-2d` con la ejecución de comandos de
  las skills desactivada por política
- **THEN** no se escribe nada
- **AND** el agente le dice cómo correr el script en su terminal, sin escribir la línea

### Requirement: `aprueba.sh` escribe una línea por cambio nombrado

Por cada cambio nombrado, `aprueba.sh` SHALL añadir al final de su `proposal.md`, en una línea
propia, `- Aprobado por el owner: AAAA-MM-DD · /ios-agent-kit:kit-aprueba`, con la fecha del día. Un
cambio se nombra por su nombre, su ruta o el principio de exactamente uno de los activos hasta un
guion. Uno ya aprobado NO SHALL reescribirse: lo dice y sigue. Si la línea no se puede escribir,
SHALL decirlo con ese cambio, no ponerlo en la bitácora y salir con 1. NO SHALL commitear.

#### Scenario: Varios a la vez

- **WHEN** se corre `aprueba.sh pedidos-2c pedidos-2d` con los dos propuestos sin aprobar
- **THEN** cada `proposal.md` acaba en su línea de aprobación, aunque no acabara en salto de línea
- **AND** `ciclo.sh` deja de dar `espera-aprobación` y da `aplica`

#### Scenario: Ya aprobado

- **WHEN** se nombra un cambio que ya lleva `- Aprobado por el owner:`
- **THEN** su `proposal.md` no cambia
- **AND** la salida dice desde cuándo está aprobado

#### Scenario: Por su principio

- **WHEN** se corre `aprueba.sh pedidos-2d` y el único cambio activo que empieza por `pedidos-2d-`
  es `pedidos-2d-hojas-y-ofertas-de-hoy`
- **THEN** ese cambio queda aprobado

#### Scenario: La escritura falla

- **WHEN** se corre `aprueba.sh pedidos-2d` y su `proposal.md` es de solo lectura
- **THEN** la salida dice «❌» con ese cambio y sale con 1
- **AND** la bitácora no gana una entrada para él

#### Scenario: Aprobado con la marca corta

- **WHEN** la línea de aprobación de `pedidos-2d` lleva detrás de la fecha `· /kit-aprueba`, la
  marca de las versiones anteriores
- **THEN** `ciclo.sh` lo cuenta como aprobado
- **AND** `aprueba.sh pedidos-2d` dice desde cuándo lo está y no cambia el fichero

### Requirement: `aprueba.sh` no aprueba a medias

`aprueba.sh` SHALL comprobar todos los nombres antes de escribir. Sin argumentos, o si alguno no es
un cambio activo —no existe, está archivado, o su principio casa con más de uno—, NO SHALL escribir
en ningún `proposal.md` ni en la bitácora, SHALL decir cuál falla y por qué, SHALL listar los
cambios propuestos sin aprobar, y SHALL salir distinto de 0.

#### Scenario: Sin argumentos

- **WHEN** se corre `aprueba.sh` sin argumentos
- **THEN** no escribe nada, lista los cambios que esperan aprobación y sale con error

#### Scenario: Uno que no existe entre varios

- **WHEN** se corre `aprueba.sh pedidos-2c pedidos-9` y `pedidos-9` no existe
- **THEN** `pedidos-2c` tampoco queda aprobado
- **AND** la salida nombra `pedidos-9`

#### Scenario: Uno archivado

- **WHEN** se nombra un cambio que solo existe en `openspec/changes/archive/`
- **THEN** no escribe nada y dice que está archivado

#### Scenario: Un principio ambiguo

- **WHEN** se corre `aprueba.sh pedidos-2` y hay activos `pedidos-2-…` y `pedidos-2-bis-…`
- **THEN** no escribe nada y nombra los dos candidatos

### Requirement: La aprobación queda en la bitácora

Si existe `openspec/ciclo.md`, `aprueba.sh` SHALL añadirle, después de escribir las líneas, una
entrada `## AAAA-MM-DD HH:MM · aprueba · <prd> → <cambios>` por cada PRD de los cambios aprobados,
con `- resultado: aprobado por el owner con /ios-agent-kit:kit-aprueba`. Los cambios sin `- PRD:`
SHALL ir en una entrada `sin PRD`. Sin `openspec/ciclo.md`, NO SHALL crearlo.

#### Scenario: En un ciclo

- **WHEN** se aprueban dos cambios del mismo PRD con `openspec/ciclo.md` presente
- **THEN** la bitácora gana una sola entrada `aprueba` con ese PRD y los dos cambios

#### Scenario: Fuera de un ciclo

- **WHEN** se aprueba un cambio en un repositorio sin `openspec/ciclo.md`
- **THEN** el `proposal.md` gana la línea y `openspec/ciclo.md` sigue sin existir

### Requirement: Un hook impide al agente escribir la aprobación

El kit SHALL declarar un hook `PreToolUse` que rechace, con un motivo que nombre
`/ios-agent-kit:kit-aprueba <cambio>`, las llamadas del agente que escriben la aprobación: añadir la línea con fecha al
`proposal.md` de un cambio activo, llamar a `Skill` con `kit-aprueba`, o un `Bash` que ejecuta
`aprueba.sh` o lleva la línea con fecha. Lo demás SHALL dejarlo pasar sin decir nada. El comando
que teclea el owner NO SHALL pasar por él.

#### Scenario: El agente añade la línea

- **WHEN** el agente hace un `Edit` que añade `- Aprobado por el owner: 2026-12-16` al
  `proposal.md` de `pedidos-2d-hojas-y-ofertas-de-hoy`
- **THEN** el hook rechaza la llamada y su motivo nombra `/ios-agent-kit:kit-aprueba`
- **AND** el `proposal.md` no cambia

#### Scenario: El agente edita un acuerdo ya aprobado

- **WHEN** el agente hace un `Edit` en un `proposal.md` aprobado que conserva su línea y no añade
  otra
- **THEN** el hook lo deja pasar

#### Scenario: El agente ejecuta el script

- **WHEN** el agente corre en `Bash` `bash "<raíz del plugin>/scripts/aprueba.sh" pedidos-2d`
- **THEN** el hook rechaza la llamada

#### Scenario: El agente lee el script

- **WHEN** el agente corre en `Bash` `bash -n scripts/aprueba.sh` o `cat scripts/aprueba.sh`
- **THEN** el hook lo deja pasar

#### Scenario: El owner teclea el comando

- **WHEN** el owner teclea `/ios-agent-kit:kit-aprueba pedidos-2d`
- **THEN** la línea se escribe, como sin el hook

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

### Requirement: La bitácora nombra los cambios que abrió una petición

Si un paso `aplica` cierra un cambio con alguna `- Para el siguiente:`, su entrada de la bitácora
SHALL llevar `- siguiente:` con el cambio al que apunta cada una.

#### Scenario: Un cambio que abrió otro

- **WHEN** un paso `aplica` archiva un cambio con `- Para el siguiente: … → clientes-4-pegar-enlace`
- **THEN** su entrada lleva `- siguiente: clientes-4-pegar-enlace`

#### Scenario: Ninguna petición

- **WHEN** el cambio no lleva ninguna `- Para el siguiente:`
- **THEN** la entrada no lleva la línea `- siguiente:`

### Requirement: La bitácora de `aplica` lleva el modelo

Cuando `ciclo.sh` recomienda un modelo, la entrada `aplica` de la bitácora SHALL llevar
`- modelo: recomendado <modelo> (<motivo>) · la sesión, <modelo>`, con el de la sesión que aplicó.

#### Scenario: Se aplica en otro modelo

- **WHEN** `ciclo.sh` recomienda Sonnet y la sesión que aplica es Opus
- **THEN** la entrada lleva `- modelo: recomendado sonnet (dominio) · la sesión, opus`

#### Scenario: Sin recomendación

- **WHEN** el cambio no lleva `- Tipo:`
- **THEN** la entrada no lleva la línea `- modelo:`

### Requirement: Una negativa de `/kit-aprueba` se lee como su salida

Cuando `aprueba.sh` se niega al cargar el comando, su mensaje SHALL llegar al owner como la salida
del comando y no como un comando que falló. Claude Code aborta un comando entero si lo que ejecuta al
cargarlo sale distinto de 0. En una terminal, `aprueba.sh` SHALL seguir saliendo distinto de 0.

#### Scenario: El owner lo elige en el menú con Intro

- **WHEN** Claude Code carga `/ios-agent-kit:kit-aprueba` sin argumentos con `pedidos-2d` sin aprobar
- **THEN** no se escribe nada y la conversación enseña los cambios que esperan
- **AND** no sale «Shell command failed»

### Requirement: El comando de aprobar se da entero

Donde el kit le dice al owner que teclee la aprobación, SHALL dar `/ios-agent-kit:kit-aprueba
<cambio>`: con argumentos, Claude Code no reconoce `/kit-aprueba`. `aprueba.sh` y `ciclo.sh` SHALL
listar así, uno por línea, los cambios que esperan; y sin argumentos, `aprueba.sh` SHALL decir que
en el menú es Tab lo que deja escribir el cambio detrás.

**Límite declarado.** Si el owner usa la forma corta en el chat, el agente puede repetirla.

#### Scenario: La lista se puede copiar

- **WHEN** se corre `aprueba.sh` sin argumentos con `pedidos-2d` sin aprobar
- **THEN** la salida trae la línea `/ios-agent-kit:kit-aprueba pedidos-2d` y nombra Tab

#### Scenario: Con un nombre que falla

- **WHEN** se corre `aprueba.sh pedidos-9`, que no existe, con `pedidos-2d` sin aprobar
- **THEN** la salida dice por qué falla `pedidos-9` y trae `/ios-agent-kit:kit-aprueba pedidos-2d`

#### Scenario: El ciclo la da por cada cambio que espera

- **WHEN** se corre `ciclo.sh` con `pedidos-2c` aprobado, y `pedidos-2d` y `pedidos-2e` sin aprobar
- **THEN** la salida trae `/ios-agent-kit:kit-aprueba pedidos-2d` y
  `/ios-agent-kit:kit-aprueba pedidos-2e`, cada una en su línea
- **AND** ninguna para `pedidos-2c`

#### Scenario: Y la de los que no son de la serie

- **WHEN** se corre `ciclo.sh` con un cambio activo sin aprobar que no lleva `- PRD:`, y otro que
  cita un PRD que no está en la carpeta
- **THEN** la salida trae la orden de los dos, cada una en su línea
