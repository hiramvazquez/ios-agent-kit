## MODIFIED Requirements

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
- **THEN** el agente no escribe la línea y le dice que teclee `/kit-aprueba pedidos-2d`
- **AND** `ciclo.sh` sigue dando `espera-aprobación`

### Requirement: Solo el owner invoca `/kit-aprueba`

`/kit-aprueba <cambio>…` SHALL llevar `disable-model-invocation: true`, para que el modelo no lo
invoque por su cuenta, y el hook de la aprobación SHALL rechazar que lo invoque también cuando el
mensaje del owner lo nombra. La línea SHALL escribirla `scripts/aprueba.sh`, ejecutado por Claude
Code al cargar el comando, y no el modelo. Si Claude Code no ejecuta el script —una política que lo
desactiva—, el comando SHALL decir al owner cómo correrlo él, y el agente NO SHALL escribir la
línea.

#### Scenario: El owner teclea el comando

- **WHEN** el owner teclea `/kit-aprueba pedidos-2d` con ese cambio propuesto sin aprobar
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

- **WHEN** el owner teclea `/kit-aprueba pedidos-2d` con la ejecución de comandos de las skills
  desactivada por política
- **THEN** no se escribe nada
- **AND** el agente le dice cómo correr el script en su terminal, sin escribir la línea

### Requirement: `aprueba.sh` escribe una línea por cambio nombrado

Por cada cambio nombrado, `aprueba.sh` SHALL añadir al final de su `proposal.md`, en una línea
propia, `- Aprobado por el owner: AAAA-MM-DD · /kit-aprueba`, con la fecha del día. Un cambio se
nombra por su nombre, por su ruta, o por el principio de exactamente uno de los activos hasta un
guion. Un cambio ya aprobado NO SHALL reescribirse: lo dice y sigue con los demás. Si la línea no
se puede escribir, SHALL decirlo con ese cambio, no ponerlo en la bitácora y salir con 1. NO SHALL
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

#### Scenario: La escritura falla

- **WHEN** se corre `aprueba.sh pedidos-2d` y su `proposal.md` es de solo lectura
- **THEN** la salida dice «❌» con ese cambio y sale con 1
- **AND** la bitácora no gana una entrada para él

## ADDED Requirements

### Requirement: Un hook impide al agente escribir la aprobación

El kit SHALL declarar un hook `PreToolUse` que rechace, con un motivo que nombre `/kit-aprueba
<cambio>`, las llamadas del agente que escriben la aprobación: añadir la línea con fecha al
`proposal.md` de un cambio activo, llamar a `Skill` con `kit-aprueba`, o un `Bash` que ejecuta
`aprueba.sh` o lleva la línea con fecha. Lo demás SHALL dejarlo pasar sin decir nada. El comando
que teclea el owner NO SHALL pasar por él.

#### Scenario: El agente añade la línea

- **WHEN** el agente hace un `Edit` que añade `- Aprobado por el owner: 2026-12-16` al
  `proposal.md` de `pedidos-2d-hojas-y-ofertas-de-hoy`
- **THEN** el hook rechaza la llamada y su motivo nombra `/kit-aprueba`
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

- **WHEN** el owner teclea `/kit-aprueba pedidos-2d`
- **THEN** la línea se escribe, como sin el hook
