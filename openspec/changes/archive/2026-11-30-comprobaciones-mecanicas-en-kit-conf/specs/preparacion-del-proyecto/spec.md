## ADDED Requirements

### Requirement: /kit-init propone las comprobaciones mecánicas

`plantillas/kit.conf.ejemplo` SHALL traer, comentadas y en un bloque propio que descomentar el
bloque KMP no activa, reglas de capa para un proyecto KMP con View, ViewModel, Logic y Module, y las
cuatro reglas con nombre. `/kit-init` SHALL proponerlas en un proyecto que tenga esas capas, y NO
SHALL activarlas sin decirlo.

#### Scenario: Una app KMP con capas

- **WHEN** se corre `/kit-init` en un proyecto con ficheros `*View.kt` y `*Logic.kt`
- **THEN** propone las reglas de capa de la plantilla con los nombres de sus módulos
