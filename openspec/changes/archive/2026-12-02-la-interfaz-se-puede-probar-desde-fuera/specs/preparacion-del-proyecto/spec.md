## ADDED Requirements

### Requirement: La plantilla enseña un paso externo de interfaz

`plantillas/kit.conf.ejemplo` SHALL traer, comentado, un `paso_externo` que ejecuta los flujos de
interfaz con Maestro, en el bloque Swift y en el KMP. Su comentario SHALL decir por qué es externo
y no `paso`: necesita un dispositivo arrancado y puede fallar por él. Y SHALL decir que arrancar el
dispositivo y fijar la versión de Maestro son cosa del proyecto.

#### Scenario: La plantilla, tal cual

- **WHEN** se busca `maestro test` en `kit.conf.ejemplo`
- **THEN** aparece en una línea comentada con `paso_externo`, en el bloque Swift y en el KMP
- **AND** el comentario dice que el dispositivo y la versión de Maestro los pone el proyecto

#### Scenario: Los bloques, descomentados

- **WHEN** se descomentan el bloque KMP y el de REGLAS de `kit.conf.ejemplo`, cada uno con su `sed`
- **THEN** los dos pasan `bash -n`
- **AND** el paso de Maestro sigue comentado: descomentar un bloque no lo activa
