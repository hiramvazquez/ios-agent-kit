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
AAAA-MM-DD`. El ciclo SHALL NOT escribirla: la escribe el owner, o el agente cuando el owner se
lo pide en el chat. Con cambios propuestos sin aprobar, ninguno aprobado pendiente y ningún PRD
por auditar ni con una auditoría que espere al owner, `ciclo.sh` SHALL dar `espera-aprobación` y
listar los que esperan.

**Límite declarado.** Es una línea en un fichero: nada técnico impide que el agente la escriba.
Lo impide la instrucción de `/kit-ciclo`, y queda en el diff del acuerdo para quien lo mire.

#### Scenario: Todo propuesto, nada aprobado

- **WHEN** todos los PRDs tienen cambio, ninguno lleva la línea de aprobación y ningún PRD
  resuelto espera auditoría
- **THEN** `ciclo.sh` da `espera-aprobación` con la lista de cambios que esperan

#### Scenario: Uno aprobado

- **WHEN** uno de los cambios lleva la línea de aprobación y no está aparcado, y ningún PRD
  resuelto espera auditoría
- **THEN** `ciclo.sh` da `aplica <ese cambio>`

### Requirement: Un cambio en curso cada vez

Mientras haya un cambio aprobado, sin archivar y sin aparcar, que ya esté empezado, `ciclo.sh`
SHALL dar `aplica` sobre ese y no sobre otro, aunque haya otros aprobados antes en el orden.
Empezado es que lleve la línea `- En curso: AAAA-MM-DD`, que `/kit-ciclo` SHALL escribir al
empezar a aplicarlo y antes de tocar nada, o que tenga alguna tarea cerrada.

#### Scenario: Uno a medias y otro aprobado

- **WHEN** el cambio de `PRD2` está aprobado con tareas cerradas y el de `PRD1` está aprobado sin
  empezar
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD2`

#### Scenario: Cortado antes de cerrar la primera tarea

- **WHEN** el cambio de `PRD2` lleva `- En curso:` sin ninguna tarea cerrada, hay código suyo sin
  commitear y el de `PRD1` está aprobado sin empezar
- **THEN** `ciclo.sh` da `aplica` sobre el de `PRD2`, no `revisa-árbol`

### Requirement: Lo que decide un humano se aparca, no se salta

Cuando un cambio en curso choca con algo que el kit reserva al owner, `/kit-ciclo` SHALL
aparcarlo con una línea `- Aparcado: <motivo>` en su acuerdo, y `ciclo.sh` SHALL NOT volver a
darlo como `aplica` mientras la lleve. Los choques que aparcan son:

- una verificación que no se pone en verde;
- un RED del revisor que no se resuelve dentro del presupuesto;
- un presupuesto agotado con un arreglo sin revisar;
- un DEVUELTO del producto o un ACUERDO-ROTO del juez;
- un cambio de alcance;
- un duplicado nuevo que toca el cambio.

#### Scenario: Un cambio aparcado

- **WHEN** el único cambio aprobado lleva `- Aparcado: RED del revisor`
- **THEN** `ciclo.sh` no lo da como `aplica`
- **AND** da el siguiente paso que quede, o `terminado` con los aparcados listados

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
del requisito sobre aparcar), `ciclo.sh` SHALL dar `revisa-árbol` y listarlos, en vez de proponer o
aplicar otro.
Es lo que deja un paso cortado entre archivar y commitear, y empezar otro encima lo mezclaría.

#### Scenario: Un archivado sin commitear

- **WHEN** un cambio se movió a `archive/` sin commitear su código y hay otro aprobado
- **THEN** `ciclo.sh` da `revisa-árbol` con los ficheros sin commitear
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
Sin nada pendiente —ningún cambio por aplicar y ningún PRD resuelto por auditar ni con una
auditoría que espere al owner—, `ciclo.sh` SHALL dar `terminado` con la lista de aparcados.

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

Con un PRD resuelto sin la línea `- Auditado: AAAA-MM-DD · N hallazgos, A altos`, `ciclo.sh` SHALL
dar `audita` con todos los PRDs resueltos que no la llevan, después de terminar un cambio en curso
y de revisar el árbol, y antes de proponer o aplicar nada. Una sola auditoría SHALL cubrirlos a
todos.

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

### Requirement: Un hallazgo alto espera al owner

Con `- Auditado:` y algún hallazgo alto, `ciclo.sh` SHALL dar `espera-auditoría <prd>` hasta que el
PRD lleve `- Auditoría vista por el owner: AAAA-MM-DD`, y mientras tanto NO SHALL proponer ni
aplicar nada. Con cero altos, SHALL seguir.

#### Scenario: Dos altos sin ver

- **WHEN** `PRD1.md` lleva `- Auditado: 2026-11-30 · 3 hallazgos, 2 altos` y no la línea del owner
- **THEN** la primera línea es `espera-auditoría docs/prd/PRD1.md`

#### Scenario: Vista por el owner

- **WHEN** además lleva `- Auditoría vista por el owner: 2026-11-30`
- **THEN** el ciclo sigue con lo siguiente
