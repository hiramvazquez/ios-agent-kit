## MODIFIED Requirements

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
