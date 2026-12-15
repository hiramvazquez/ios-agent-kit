# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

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
