## ADDED Requirements

### Requirement: /kit-init propone un `Explore` en Haiku

`/kit-init` SHALL proponer copiar `plantillas/Explore.md.ejemplo` a `.claude/agents/Explore.md` del
proyecto, y SHALL escribirlo solo con el sí del owner. La plantilla SHALL llamarse `Explore`, llevar
`model: haiku` y solo herramientas de lectura. Si el proyecto ya tiene un
`.claude/agents/Explore.md`, NO SHALL tocarlo.

#### Scenario: El owner dice que sí

- **WHEN** `/kit-init` lo propone y el owner acepta
- **THEN** el proyecto gana `.claude/agents/Explore.md` con `model: haiku`

#### Scenario: Ya tiene uno

- **WHEN** el proyecto ya tiene `.claude/agents/Explore.md`
- **THEN** `/kit-init` lo dice y no lo propone
