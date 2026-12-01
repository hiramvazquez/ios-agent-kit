# skills-de-lenguaje Specification

## Purpose

Que el agente que escribe código en un proyecto con el kit tenga las reglas del lenguaje que está
escribiendo, y solo esas, sacadas de las guías oficiales y no inventadas.

## Requirements

### Requirement: Cada skill de lenguaje dice a qué ficheros aplica

El kit SHALL traer una skill por lenguaje que soporta: `swift-swiftui` para Swift y
`kotlin-compose` para Kotlin con KMP y Compose Multiplatform. La descripción de cada una SHALL
nombrar los ficheros a los que aplica, de modo que con un `.kt` no se cargue la de Swift ni con un
`.swift` la de Kotlin.

#### Scenario: Las dos descripciones

- **WHEN** se leen las descripciones de las dos skills
- **THEN** la de `swift-swiftui` nombra los `.swift`, y la de `kotlin-compose` los `.kt`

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

### Requirement: El plugin valida con la skill nueva

`claude plugin validate --strict` y la autocomprobación del kit SHALL pasar con las dos skills.

#### Scenario: Antes de publicar

- **WHEN** se corren el validador y `scripts/autocomprueba.sh`
- **THEN** los dos salen en verde
