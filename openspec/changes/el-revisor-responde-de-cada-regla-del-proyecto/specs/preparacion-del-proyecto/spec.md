## ADDED Requirements

### Requirement: /kit-init propone las normas del proyecto

`plantillas/kit.conf.ejemplo` SHALL traer `NORMAS` comentado, con un ejemplo. `/kit-init` SHALL
proponer `NORMAS` con las secciones de `AGENTS.md` y de la doc de arquitectura que contienen normas
de capa, y la numeración que les falte. NO SHALL editar `AGENTS.md` ni la doc: la numeración la
aplica el owner.

#### Scenario: Un AGENTS.md con normas sin número

- **WHEN** se corre `/kit-init` en un proyecto cuyo `AGENTS.md` tiene una sección «Capas» con
  viñetas sin número
- **THEN** propone `NORMAS` con esa sección y un número para cada viñeta
- **AND** `AGENTS.md` no cambia

### Requirement: El acuerdo dice dónde vive cada regla de negocio nueva

La regla `proposal` de `plantillas/openspec-config.yaml.ejemplo` SHALL pedir, para cada regla de
negocio nueva, un criterio que diga en qué método de qué Logic vive y qué test de esa Logic la fija.
Si `openspec/config.yaml` ya existe y no lo pide, `/kit-init` SHALL proponer añadirlo, sin quitar
nada.

#### Scenario: La plantilla

- **WHEN** se busca `LogicTest` en `openspec-config.yaml.ejemplo`
- **THEN** aparece en la regla `proposal`, con un ejemplo de criterio

#### Scenario: Un config.yaml que ya existe

- **WHEN** se corre `/kit-init` en un proyecto con `openspec/config.yaml` que no lo pide
- **THEN** propone la línea nueva y el resto del fichero no cambia
