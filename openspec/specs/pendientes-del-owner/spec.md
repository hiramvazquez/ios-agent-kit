# pendientes-del-owner Specification

## Purpose

Que lo que espera del owner —pruebas en un dispositivo, datos, despliegues, ficheros— esté escrito
donde un script lo lea, con fecha y lo que bloquea, y que una prueba suya cuente como hecha solo
con su resultado, en el dispositivo que se pidió. Lo que **no** pretende: comprobar que la prueba
se hizo de verdad, ni que su resultado diga lo bastante; el kit lee texto.

## Requirements

### Requirement: Una prueba del owner es una tarea del cambio

Lo que un cambio espera del owner SHALL escribirse como tarea de su `tasks.md`, con `Owner` al
principio de su texto: `Owner, en <dispositivo>: <qué>` para una prueba en un dispositivo, y
`Owner: <qué>` para lo demás —desplegar, cargar datos, dar un fichero—. Un cambio con una de estas
tareas sin contestar NO SHALL contar como completo.

#### Scenario: Una prueba en el iPhone

- **WHEN** un cambio necesita que el owner compruebe algo en su iPhone
- **THEN** su `tasks.md` lleva una tarea `- [ ] N.M Owner, en iPhone: <qué hace y qué tiene que ver>`

#### Scenario: Un despliegue del owner

- **WHEN** un cambio necesita que el owner despliegue una función del servidor
- **THEN** su `tasks.md` lleva una tarea `- [ ] N.M Owner: <qué despliega>`, sin dispositivo

### Requirement: El resultado va debajo de la tarea, y la cierra

El resultado SHALL escribirse en una línea debajo de su tarea, `- Resultado: AAAA-MM-DD ·
<dispositivo> · <veredicto>`, sin dispositivo en una tarea que no lo lleva. El veredicto SHALL ser
`bien`, `falla: <qué>`, `falla: <qué> → <cambio>` o, sin dispositivo, `hecho`. La tarea SHALL
marcarse `[x]` solo junto con un resultado. Lo escribe el owner, o el agente con sus palabras.

#### Scenario: El owner dice en el chat que salió bien

- **WHEN** el owner dice que la prueba 6.1 salió bien en su iPhone 15 Pro, en Release
- **THEN** debajo de la 6.1 queda `- Resultado: <fecha> · iPhone 15 Pro · Release · bien`
- **AND** la 6.1 se marca `[x]`

#### Scenario: Pedir la prueba no la cierra

- **WHEN** el agente avisa al owner de que tiene una prueba pendiente
- **THEN** la tarea sigue `[ ]`

### Requirement: Cuándo una prueba del owner cuenta como contestada

Una tarea del owner SHALL contar como contestada solo si está marcada y su último resultado es
`bien` o `hecho`, o `falla` con otro cambio que exista, activo o archivado. Un resultado con
algún trozo que empiece por `falla` SHALL ser una falla. Con dispositivo, cada palabra del de la tarea SHALL estar en el del
resultado, y un resultado en el simulador o en el emulador NO SHALL valer para una tarea que no los
nombre.

#### Scenario: En el simulador, para una prueba en iPhone

- **WHEN** la tarea dice `Owner, en iPhone:` y su resultado dice `simulador iPhone 17 Pro · bien`
- **THEN** no cuenta como contestada, por otro dispositivo

#### Scenario: Marcada sin resultado

- **WHEN** la tarea está `[x]` y no tiene ninguna línea de resultado
- **THEN** no cuenta como contestada

#### Scenario: Una falla que arregla otro cambio

- **WHEN** el resultado es `falla: la lista sale en blanco → pedidos-2f` y existe
  `openspec/changes/pedidos-2f`
- **THEN** cuenta como contestada

#### Scenario: Una falla que apunta a su propio cambio

- **WHEN** el resultado de una tarea de `pedidos-2b` es `falla: la lista sale en blanco → pedidos-2b`
- **THEN** no cuenta como contestada: la falla se arregla en otro cambio, ligado, que abre
  `/kit-telefono`

#### Scenario: Una falla suelta

- **WHEN** el resultado es `falla: la lista sale en blanco`, sin cambio
- **THEN** no cuenta como contestada

### Requirement: Lo que no es de ningún cambio va en un fichero

Lo que espera del owner y no es de ningún cambio SHALL escribirse en
`openspec/pendientes-del-owner.md`, una línea por pendiente: `- [ ] AAAA-MM-DD · <qué> · bloquea:
<qué, o nada>`, y `[x]` cuando se haga. Lo que es de un cambio NO SHALL copiarse aquí: es su tarea.

**Límites declarados.** Todo esto es texto. Nada comprueba que la prueba se hiciera, que su
resultado no sea vago, ni que el código no cambiara después de anotarla. Una tarea del owner con
otro formato cuenta como tarea del agente.

#### Scenario: Unos precios que carga el owner

- **WHEN** quedan por cargar los precios de solo secado, y no son de ningún cambio activo
- **THEN** `pendientes-del-owner.md` gana `- [ ] <fecha> · cargar los precios de solo secado ·
  bloquea: nada`
- **AND** la bitácora, si lo menciona, lo nombra sin ser el único sitio donde está
