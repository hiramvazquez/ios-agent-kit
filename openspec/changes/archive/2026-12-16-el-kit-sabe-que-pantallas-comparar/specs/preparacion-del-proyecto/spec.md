## ADDED Requirements

### Requirement: La plantilla enseña cómo dejar las capturas

El bloque KMP de `plantillas/kit.conf.ejemplo` SHALL traer `CAPTURAS` y `COMPONENTES`, comentadas,
y un comentario con el patrón del test que pinta una pantalla a imagen en la JVM: el tamaño y los
datos de la maqueta, el nombre de su fichero y guardar sin tragarse el fallo. SHALL decir que ese
test no se salta por estar al día y que el kit no instala librerías.

#### Scenario: La plantilla, tal cual

- **WHEN** se busca `CAPTURAS` y `COMPONENTES` en `kit.conf.ejemplo`
- **THEN** aparecen comentadas en el bloque KMP, con el patrón del test

#### Scenario: El bloque, descomentado

- **WHEN** se descomenta el bloque KMP con su `sed`
- **THEN** pasa `bash -n`
- **AND** `CAPTURAS` y `COMPONENTES` siguen comentadas: descomentar el bloque no las activa
