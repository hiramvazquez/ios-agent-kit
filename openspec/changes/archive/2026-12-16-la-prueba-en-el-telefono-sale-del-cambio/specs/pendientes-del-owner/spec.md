## MODIFIED Requirements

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

