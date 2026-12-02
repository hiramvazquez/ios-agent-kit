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

### Requirement: Lo que toca un test de interfaz lleva un identificador estable

Cada skill de lenguaje SHALL pedir que un elemento con el que un test de interfaz interactúa lleve
un identificador estable, con la API de su lenguaje: `Modifier.testTag` en `kotlin-compose` y
`accessibilityIdentifier(_:)` en `swift-swiftui`. Cada regla SHALL enlazar la documentación
oficial que la respalda. En `swift-swiftui`, SHALL ir en una sección que diga que no sale de
SwiftAgents.

#### Scenario: La regla en kotlin-compose

- **WHEN** se lee la sección «Compose» de `kotlin-compose`
- **THEN** pide `Modifier.testTag` en lo que toca un test de interfaz
- **AND** su enlace lleva a una guía oficial que dice que en iOS ese tag es el
  `accessibilityIdentifier`

#### Scenario: La regla en swift-swiftui

- **WHEN** se lee `swift-swiftui`
- **THEN** pide `accessibilityIdentifier(_:)` en lo que toca un test de interfaz, con el enlace a
  la documentación de Apple
- **AND** la sección donde está dice que esa regla no sale de SwiftAgents

### Requirement: Lo que solo vale en Android va marcado aparte

En `kotlin-compose`, la regla de exponer los `testTag` a las herramientas que leen la jerarquía
desde fuera de Compose (`testTagsAsResourceId`) SHALL ir marcada aparte como de Android, no en
«Compose». SHALL enlazar la guía de Android que la describe.

#### Scenario: Un proyecto KMP que lee la skill

- **WHEN** se busca `testTagsAsResourceId` en `kotlin-compose`
- **THEN** aparece solo en una sección marcada como de Android, con su enlace
