## ADDED Requirements

### Requirement: Las reglas del lenguaje entran en la lista del auditor

El auditor SHALL leer la skill del kit de cada lenguaje del repositorio —`kotlin-compose` si hay
`.kt`, `swift-swiftui` si hay `.swift`— y SHALL meter sus reglas en su lista de reglas, por debajo
de las del proyecto: donde discrepen, SHALL ganar las del proyecto. Las de nombres y forma NO SHALL
ser hallazgos.

#### Scenario: Una app KMP con su app de iOS en Swift

- **WHEN** el repositorio tiene `.kt` y `.swift`
- **THEN** el auditor lee las dos skills y comprueba sus reglas sobre el código de cada lenguaje

#### Scenario: Una regla del proyecto que discrepa

- **WHEN** el `AGENTS.md` del proyecto permite algo que la skill desaconseja
- **THEN** el auditor no lo da como hallazgo
