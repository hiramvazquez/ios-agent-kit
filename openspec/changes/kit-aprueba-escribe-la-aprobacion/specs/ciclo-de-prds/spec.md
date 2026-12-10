## MODIFIED Requirements

### Requirement: Nada se aplica sin la aprobación del owner

Un cambio SHALL aplicarse solo si su `proposal.md` lleva la línea `- Aprobado por el owner:
AAAA-MM-DD`. La escribe el owner, a mano o con `/kit-aprueba`. Ni el ciclo ni el agente SHALL
escribirla, aunque el owner se lo pida en el chat: el agente le dice que teclee el comando. Con
cambios propuestos sin aprobar, ninguno aprobado pendiente y ningún PRD por auditar ni con una
auditoría que espere al owner, `ciclo.sh` SHALL dar `espera-aprobación` y listar los que esperan.

**Límite declarado.** Nada técnico impide que el agente edite el `proposal.md`:
`disable-model-invocation` solo le impide invocar `/kit-aprueba`. Lo impide la instrucción de
`/kit-ciclo`, y queda en el diff del acuerdo para quien lo mire.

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
- **THEN** el agente no escribe la línea y le dice que teclee `/kit-aprueba pedidos-2d`
- **AND** `ciclo.sh` sigue dando `espera-aprobación`

## ADDED Requirements

### Requirement: Solo el owner invoca `/kit-aprueba`

`/kit-aprueba <cambio>…` SHALL llevar `disable-model-invocation: true`, para que el modelo no lo
invoque por su cuenta. La línea SHALL escribirla `scripts/aprueba.sh`, ejecutado por Claude Code al
cargar el comando, y no el modelo. Si Claude Code no ejecuta el script —una política que lo
desactiva—, el comando SHALL decir al owner cómo correrlo él, y el agente NO SHALL escribir la
línea.

#### Scenario: El owner teclea el comando

- **WHEN** el owner teclea `/kit-aprueba pedidos-2d` con ese cambio propuesto sin aprobar
- **THEN** el `proposal.md` de `pedidos-2d` gana la línea de aprobación
- **AND** la conversación enseña la salida del script

#### Scenario: El modelo intenta invocarlo

- **WHEN** el modelo intenta invocar `/kit-aprueba` sin que el mensaje del owner lo contenga
- **THEN** no se carga y no se escribe nada

#### Scenario: La inyección de comandos está desactivada

- **WHEN** el owner teclea `/kit-aprueba pedidos-2d` con la ejecución de comandos de las skills
  desactivada por política
- **THEN** no se escribe nada
- **AND** el agente le dice cómo correr el script en su terminal, sin escribir la línea

### Requirement: `aprueba.sh` escribe una línea por cambio nombrado

Por cada cambio nombrado, `aprueba.sh` SHALL añadir al final de su `proposal.md`, en una línea
propia, `- Aprobado por el owner: AAAA-MM-DD · /kit-aprueba`, con la fecha del día. Un cambio se
nombra por su nombre, por su ruta, o por el principio de exactamente uno de los activos hasta un
guion. Un cambio ya aprobado NO SHALL reescribirse: lo dice y sigue con los demás. NO SHALL
commitear.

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
con `- resultado: aprobado por el owner con /kit-aprueba`. Los cambios sin `- PRD:` SHALL ir en una
entrada `sin PRD`. Sin `openspec/ciclo.md`, NO SHALL crearlo.

#### Scenario: En un ciclo

- **WHEN** se aprueban dos cambios del mismo PRD con `openspec/ciclo.md` presente
- **THEN** la bitácora gana una sola entrada `aprueba` con ese PRD y los dos cambios

#### Scenario: Fuera de un ciclo

- **WHEN** se aprueba un cambio en un repositorio sin `openspec/ciclo.md`
- **THEN** el `proposal.md` gana la línea y `openspec/ciclo.md` sigue sin existir
