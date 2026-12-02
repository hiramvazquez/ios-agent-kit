## ADDED Requirements

### Requirement: El revisor consulta la skill del lenguaje de su rodaja

Si la rodaja trae ficheros `.kt` o `.swift`, el revisor SHALL consultar antes de su veredicto la
skill del kit de ese lenguaje —`kotlin-compose` o `swift-swiftui`—, entera o buscando en ella lo
que necesita, y solo la de los lenguajes que trae. Una regla suya incumplida SHALL ser hallazgo
solo si rompe algo; si no, SHALL ir como opcional. Donde la skill y las reglas del proyecto
discrepen, SHALL ganar las del proyecto.

#### Scenario: Una rodaja de Kotlin

- **WHEN** la rodaja trae ficheros `.kt`
- **THEN** el revisor consulta `kotlin-compose` antes de dar su veredicto

#### Scenario: Una rodaja solo de Swift

- **WHEN** la rodaja trae ficheros `.swift` y ningún `.kt`
- **THEN** el revisor consulta `swift-swiftui` y no consulta `kotlin-compose`

#### Scenario: Una regla de forma

- **WHEN** la rodaja incumple una regla de la skill sobre nombres o forma, y no rompe nada
- **THEN** el revisor la da como opcional, no como hallazgo
