## ADDED Requirements

### Requirement: La doc de arquitectura se declara en kit.conf

`plantillas/kit.conf.ejemplo` SHALL traer `ARQUITECTURA` comentado, con la ruta de un ejemplo.
`/kit-init` SHALL proponer declararla si `AGENTS.md` o `CLAUDE.md` nombran una doc de arquitectura,
con esa ruta.

#### Scenario: Un CLAUDE.md que nombra su doc

- **WHEN** se corre `/kit-init` en un proyecto cuyo `CLAUDE.md` dice que la arquitectura está en
  `docs/ARQUITECTURA.md`
- **THEN** propone `ARQUITECTURA="docs/ARQUITECTURA.md"` en `kit.conf`

### Requirement: /kit-init dice qué frase cubre cada regla que propone

Al proponer las reglas de `reglas()`, `/kit-init` SHALL decir, para cada una, qué frase de `AGENTS.md`
o de la doc de arquitectura comprueba. NO SHALL editar esos ficheros: lo que se hace con la frase lo
decide el owner.

#### Scenario: Una regla de capa

- **WHEN** `/kit-init` propone «View sin Logic ni datos» en un proyecto cuyo `AGENTS.md` dice que la
  View nunca referencia un Logic, un Service ni un Store
- **THEN** cita esa frase junto a la regla
- **AND** `AGENTS.md` no cambia
