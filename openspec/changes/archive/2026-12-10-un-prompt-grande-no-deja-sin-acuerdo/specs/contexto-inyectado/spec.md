## ADDED Requirements

### Requirement: El acuerdo se inyecta con una entrada de cualquier tamaño

El hook SHALL inyectar el acuerdo sea cual sea el tamaño de su entrada: una grande NO SHALL
hacerle salir sin emitir nada. SHALL declarar el evento leyéndolo de la entrada si cabe en lo que
lee con su tope de un segundo; si no cabe, SHALL declarar `UserPromptSubmit`.

**Límites declarados:** ese segundo da para unos 2,5 MiB por tubería en macOS, en reposo. Se prueba
dándole la entrada al script, no en una sesión real.

#### Scenario: Un prompt de más de 1 MiB

- **WHEN** el hook corre como `UserPromptSubmit` con una entrada de más de 1 MiB que cabe en lo que
  lee en su segundo
- **THEN** sale con 0
- **AND** el JSON que emite declara `UserPromptSubmit` y lleva el acuerdo en `additionalContext`

#### Scenario: Una entrada de SessionStart de más de 1 MiB

- **WHEN** el hook corre como `SessionStart` con una entrada de más de 1 MiB que cabe en lo que lee
  en su segundo
- **THEN** el JSON que emite declara `SessionStart`

#### Scenario: Una entrada que no cabe en el segundo

- **WHEN** el hook recibe por tubería una entrada mayor que lo que lee en su segundo
- **THEN** sale con 0
- **AND** el JSON que emite declara `UserPromptSubmit` y lleva el acuerdo en `additionalContext`
