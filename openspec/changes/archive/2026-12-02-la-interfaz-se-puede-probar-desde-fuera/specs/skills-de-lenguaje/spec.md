## ADDED Requirements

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
