## ADDED Requirements

### Requirement: Cada regla escrita dice quién la comprueba

En su lista de reglas del proyecto, el auditor SHALL decir de cada una quién la comprueba: una
`regla` o un `paso` de `kit.conf`, por su nombre; un test; el compilador; o nadie. «Nadie» SHALL
distinguir la regla que se puede comprobar buscando texto de la que es de juicio.

#### Scenario: Una regla que ya está en kit.conf

- **WHEN** `AGENTS.md` dice «No uses `!!`» y `kit.conf` tiene una `regla` que lo busca
- **THEN** la lista dice que la comprueba esa `regla`, por su nombre

#### Scenario: Una regla de juicio

- **WHEN** `AGENTS.md` dice «No pongas lógica de negocio en el ViewModel»
- **THEN** la lista dice que nadie la comprueba y que es de juicio
- **AND** no propone una `regla` para ella

### Requirement: El auditor propone, probada, la regla de texto que falta

Para cada regla que nadie comprueba y que se puede buscar como texto en el código de producción, el
auditor SHALL proponer la línea `regla` de `kit.conf`. SHALL probarla antes con `reglas.py` sobre el
código de hoy, sin cambiar el repositorio, y SHALL decir cuántos casos da. Una propuesta NO SHALL
contar como hallazgo.

#### Scenario: Una regla escrita que nadie comprueba

- **WHEN** `AGENTS.md` dice «No uses `!!`», `kit.conf` no lo busca y el código no tiene ninguno
- **THEN** el auditor propone una `regla` que busca `!!` en los `.kt`
- **AND** dice que, probada sobre el código de hoy, da 0 casos
- **AND** su línea `AUDITORÍA:` no la cuenta
