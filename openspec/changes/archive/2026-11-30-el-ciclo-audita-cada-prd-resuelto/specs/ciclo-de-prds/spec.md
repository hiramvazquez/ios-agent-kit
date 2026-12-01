## ADDED Requirements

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

## MODIFIED Requirements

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
