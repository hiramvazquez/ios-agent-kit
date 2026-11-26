## MODIFIED Requirements

### Requirement: Cada ronda deja escrito su veredicto en el acuerdo

Tras cada ronda del juez, quien lo invoca SHALL anotar el resultado en el acuerdo del cambio, en
una línea.

1. La línea SHALL decir qué ronda es, qué veredicto dio y qué pasó con el comportamiento: que algún
   arreglo cambió lo que hace el código que se entrega, que ninguno lo cambió, o que el juez pidió
   cambiarlo y no se hizo.
2. SHALL escribirla **quien invoca**, NO el sub-agente.
3. El sitio SHALL ser `tasks.md`, o el final de `proposal.md` cuando el cambio no lleve lista de
   tareas.
4. Las pasadas del revisor SHALL anotarse también, en el mismo sitio y con el mismo formato de
   ronda y veredicto, pero las escribe el kit al marcar la rodaja (`coste-del-juicio`, «El kit
   cuenta las rondas del revisor contra su presupuesto»), no quien orquesta a mano.

Existe porque el tope del juicio cuenta rondas y el juez es un sub-agente que empieza en blanco en
cada invocación: sin esa línea no tiene contador. Es el único dato que el tope consume, y por eso es
lo único que se pide.

La 2 protege algo: los prompts de `agents/` prohíben escribir a los agentes a propósito, porque
editar el acuerdo que se juzga es el fraude que el juez existe para impedir.

**Límite declarado.** Nadie comprueba que se anote. Un orquestador que se lo salte deja el tope sin
contador.

#### Scenario: Una ronda de juez que devuelve el cambio

- **WHEN** el juez devuelve un veredicto y quien lo invocó termina con lo que señaló
- **THEN** el acuerdo gana una línea con la ronda, el veredicto y qué pasó con el comportamiento

#### Scenario: El juez pide mover el comportamiento y no se mueve

- **WHEN** el juez señala algo que cambiaría lo que el código hace y quien lo invocó no lo hace
- **THEN** la línea lo dice como desacuerdo abierto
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
- **AND** la línea la ha escrito quien lo invocó
