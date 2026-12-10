## ADDED Requirements

### Requirement: /kit-init pregunta las referencias de arquitectura

`/kit-init` SHALL preguntar al owner si el proyecto sigue la arquitectura de otro. SHALL proponer
como candidatas las dependencias que traen `AGENTS.md` y los proyectos que `AGENTS.md` o
`CLAUDE.md` citan como origen. SHALL escribir en `REFERENCIAS` de `kit.conf` solo las que el owner
confirme. NO SHALL escribirlas sin respuesta.

#### Scenario: Un AGENTS.md que dice de dónde sale

- **WHEN** se corre `/kit-init` en un proyecto cuyo `AGENTS.md` dice que sale de AppStarter y de
  AppFoundation
- **THEN** propone las dos como referencias y pregunta dónde están
- **AND** `kit.conf` solo lleva las que el owner confirma

#### Scenario: Sin referencias

- **WHEN** el owner dice que el proyecto no sigue a ninguno
- **THEN** `kit.conf` no lleva `REFERENCIAS`

### Requirement: Las plantillas enseñan las referencias y su contraste

`plantillas/kit.conf.ejemplo` SHALL traer `REFERENCIAS` comentado, con un ejemplo por ruta y otro
con `paquete:`. La regla `design` de `plantillas/openspec-config.yaml.ejemplo` SHALL pedir, si hay
referencias, una línea `Contraste:` en cada decisión que toca una pieza que una referencia también
tiene, con una de tres formas: `igual`; `se aparta`, con en qué, qué se pierde y por qué; o
`ninguna referencia lo cubre`, con qué se buscó.

#### Scenario: La plantilla de OpenSpec

- **WHEN** se busca `Contraste:` en `openspec-config.yaml.ejemplo`
- **THEN** aparece en la regla `design`, con las tres formas

#### Scenario: La plantilla de kit.conf

- **WHEN** se busca `REFERENCIAS` en `kit.conf.ejemplo`
- **THEN** aparece comentado, con una ruta y con `paquete:`
