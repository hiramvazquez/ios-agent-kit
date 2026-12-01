## ADDED Requirements

### Requirement: Las propuestas de dinero llevan la configuración mal

`plantillas/openspec-config.yaml.ejemplo` SHALL pedir, en las reglas de la propuesta, que una
propuesta que toca dinero, permisos o borrado de datos incluya al menos un escenario con la
configuración equivocada o desfasada.

#### Scenario: Un proyecto recién preparado

- **WHEN** `/kit-init` deja el `openspec/config.yaml` de la plantilla
- **THEN** sus reglas de propuesta llevan esa regla
