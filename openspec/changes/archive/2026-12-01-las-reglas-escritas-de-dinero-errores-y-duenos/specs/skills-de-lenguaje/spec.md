## MODIFIED Requirements

### Requirement: Las reglas de una skill citan su fuente

Cada regla de `kotlin-compose` SHALL citar la guía oficial de la que sale —Kotlin, KMP o
Compose—, resumida y no copiada. En su sección «Del kit», una regla SHALL citar en su lugar el
fallo real que la motiva, con su proyecto y su fichero. Las reglas SHALL ser para el código que se
escriba desde ahora, no una lista de deuda del proyecto.

#### Scenario: Una regla sin fuente

- **WHEN** se revisa la skill
- **THEN** toda regla fuera de «Del kit» lleva el enlace de su guía, y ese enlace dice lo que la
  regla resume

#### Scenario: Una regla del kit

- **WHEN** se revisa la sección «Del kit»
- **THEN** cada regla cita el fallo real que la motiva
