## MODIFIED Requirements

### Requirement: Cada ronda deja escrito su veredicto en el acuerdo

Tras cada ronda del juez, el acuerdo SHALL ganar una línea —en `tasks.md`, o al final de
`proposal.md` sin lista— con la ronda, el veredicto y el comportamiento: `sí`, `no` o «se pidió y no
se hizo». La SHALL escribir el kit (`rodaja.sh --juzgada <cambio> sí|no|pedido`), con el veredicto
de `.agent-kit/aceptacion.txt` y las comprobaciones del informe del revisor. NO la SHALL escribir el
sub-agente. Es el contador del tope del juez, que empieza en blanco en cada invocación.

**Límite declarado.** Una línea escrita a mano se cuenta igual, aunque no cite informe.

#### Scenario: Una ronda de juez que devuelve el cambio

- **WHEN** el juez devuelve DEVUELTO, quien lo invocó arregla y uno de sus arreglos cambia el
  código, y ejecuta `rodaja.sh --juzgada <cambio> sí`
- **THEN** el acuerdo gana `- Ronda N del juez: DEVUELTO · comportamiento: sí · informe <huella>`

#### Scenario: El veredicto sale del informe

- **WHEN** `aceptacion.txt` dice `VERDICT: ACUERDO-ROTO`
- **THEN** la línea dice ACUERDO-ROTO, sin que quien invoca lo teclee

#### Scenario: Sin informe, o con uno ya citado

- **WHEN** no existe `aceptacion.txt`, su sha256 no es el de su cabecera, o una ronda anterior del
  juez del cambio ya citó su huella
- **THEN** no se escribe ninguna línea, y la salida dice por qué

#### Scenario: El juez pide mover el comportamiento y no se mueve

- **WHEN** el juez señala algo que cambiaría lo que el código hace, quien lo invocó no lo hace, y
  ejecuta `rodaja.sh --juzgada <cambio> pedido`
- **THEN** la línea dice «comportamiento: se pidió y no se hizo» como desacuerdo abierto
- **AND** esa ronda no cuenta como limpia para el tope

#### Scenario: Una pasada de revisor

- **WHEN** el revisor devuelve GREEN, AMBER o RED y quien orquesta marca la rodaja con ese
  veredicto
- **THEN** el acuerdo gana la línea de esa ronda del revisor, escrita por el kit
- **AND** el sub-agente revisor no ha escrito nada

#### Scenario: Un cambio sin lista de tareas

- **WHEN** el cambio se acogió a saltarse `tasks.md` y pasa por el juez
- **THEN** la línea va al final de `proposal.md`

#### Scenario: El sub-agente no escribe

- **WHEN** termina una invocación del juez
- **THEN** el sub-agente no ha modificado ningún fichero del acuerdo
- **AND** la línea la ha escrito el kit
