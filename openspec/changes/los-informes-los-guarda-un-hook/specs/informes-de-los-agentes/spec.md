# informes-de-los-agentes Specification

## Purpose

Que el informe de cada agente del kit lo guarde Claude Code al terminar el agente, y no quien
orquesta: así lo que marca una ronda es lo que dijo el agente, no una copia que pudo cambiar.

Lo que **no** pretende: que el informe diga la verdad, ni saber de qué cambio es.

## ADDED Requirements

### Requirement: Un hook guarda el informe de cada agente del kit

Al terminar una pasada del revisor, el juez, el visual o el auditor del kit, un hook SHALL escribir
su informe en `.agent-kit/revisor.txt`, `aceptacion.txt`, `visual.txt` o `auditor.txt`, en la raíz
del repositorio de la sesión. El informe SHALL ser lo que la pasada entregó con `SubagentHandback`,
o, si no entregó nada así, su último mensaje. Una cabecera SHALL decir el agente, su `agent_id`, la
hora, la vía y el sha256 del informe. Otros agentes NO SHALL dejar fichero.

#### Scenario: El agente entrega con SubagentHandback

- **WHEN** el revisor entrega su informe con `SubagentHandback` y su último mensaje es «Now the UI
  tests and others reading login.»
- **THEN** `revisor.txt` guarda el informe entregado, no esa frase
- **AND** su cabecera dice la vía `SubagentHandback`

#### Scenario: El agente acaba con su mensaje

- **WHEN** el juez acaba sin `SubagentHandback` y su último mensaje trae `VERDICT: ACEPTADO`
- **THEN** `aceptacion.txt` guarda ese mensaje, con la vía `SubagentStop`

#### Scenario: Un agente que no es del kit

- **WHEN** termina un agente `general-purpose` o el `reviewer` de otro plugin
- **THEN** no se escribe ni se borra ningún fichero de `.agent-kit/`

#### Scenario: El sha256 es el del informe

- **WHEN** se calcula el sha256 de lo que va detrás de la cabecera de `revisor.txt`
- **THEN** es el que dice su cabecera

### Requirement: Cada fichero guarda la última pasada de su agente

Una pasada nueva de un agente del kit SHALL sustituir su fichero, también la de un agente
reanudado. Si la pasada no entregó nada —ni `SubagentHandback` ni un último mensaje con texto— el
hook SHALL borrar el fichero, para que no quede el de una pasada anterior. Lo que la pasada aparte
mientras corre SHALL ir junto a su `agent_id` y desaparecer al terminar.

**Límite declarado.** Dos pasadas del mismo agente a la vez se pisan: queda la última en terminar.

#### Scenario: Se reanuda al revisor

- **WHEN** el revisor entrega un informe, se le reanuda para que lo repita entero, y lo repite
- **THEN** `revisor.txt` guarda el segundo, con el mismo `agent_id`

#### Scenario: Una pasada sin informe

- **WHEN** el revisor acaba sin entrega y sin texto, y había un `revisor.txt` de antes
- **THEN** `revisor.txt` ya no existe

### Requirement: El informe va al repositorio de la sesión

El hook SHALL escribir en la raíz git del directorio de la sesión, y fuera de un repositorio no
SHALL escribir nada. Quien lee el informe —`rodaja.sh`— SHALL buscarlo en su propio repositorio, y
si no está SHALL decir que lo guarda el hook en el repositorio donde se abrió la sesión.

**Límite declarado.** Una sesión abierta en un repositorio no deja informes para otro: para marcar
las rondas de un cambio, la sesión se abre en el repositorio del cambio.

#### Scenario: Sesión abierta en otro repositorio

- **WHEN** la sesión está abierta en AppStarter y el revisor revisa un cambio de `ios-agent-kit`
- **THEN** el informe queda en `AppStarter/.agent-kit/revisor.txt`
- **AND** `rodaja.sh --revisada` en `ios-agent-kit` no anota la ronda y dice dónde lo guarda el hook

### Requirement: El agente no escribe los informes

Un hook `PreToolUse` SHALL rechazar, con salida 2 y un motivo, un `Edit`, `Write`, `MultiEdit` o
`NotebookEdit` sobre uno de los cuatro informes o lo apartado por el hook, y un `Bash` que los
nombre. El motivo SHALL decir que el informe lo guarda un hook. Lo demás SHALL pasar, y también lo
que no pueda leer.

**Límite declarado.** Solo ve el texto: una ruta por trozos, un script escrito antes o un MCP se le
escapan. Leerlos desde `Bash` también se rechaza; se leen con `Read`.

#### Scenario: Quien orquesta copia el informe

- **WHEN** quien orquesta hace `Write` de `.agent-kit/revisor.txt`
- **THEN** la llamada no se hace y el agente ve el motivo

#### Scenario: Desde Bash

- **WHEN** un `Bash` lleva `cat > .agent-kit/aceptacion.txt <<'EOF'`
- **THEN** la llamada no se hace

#### Scenario: Lo demás pasa

- **WHEN** un `Edit` toca `scripts/rodaja.sh`, o un `Bash` lee `.agent-kit/verificacion.txt`
- **THEN** la llamada se hace sin decir nada

#### Scenario: Sin entrada que leer

- **WHEN** el hook recibe un JSON roto
- **THEN** deja pasar la llamada
