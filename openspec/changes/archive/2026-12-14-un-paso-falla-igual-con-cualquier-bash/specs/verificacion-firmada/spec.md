## ADDED Requirements

### Requirement: El resultado de un paso no depende de la versión de bash

Un comando que falla en `reglas()`, o en un paso con `set -e`, SHALL poner el paso en rojo igual con
el `bash` 3.2 de macOS que con bash 5, y también en un `paso_externo`.

**Límite declarado.** Diferencias conocidas: un `paso` en una condición —`if`, `while`, `!`, `||`,
`&&`— pierde con bash 5 el `set -e` de su función; con 3.2, un `[[ … ]]` o un `(( … ))` que falla no
para un `set -e`, y en `reglas()` no cuentan ni esos ni un `( … )`.

#### Scenario: Un comando de reglas() que no existe, con bash 5

- **WHEN** `reglas()` llama a una regla que no existe y la verificación corre con bash 5
- **THEN** el paso «reglas del proyecto» sale en rojo y no hay firma válida

#### Scenario: Un paso con set -e cuyo primer comando falla

- **WHEN** un paso es una función de `kit.conf` que hace `set -e`, su primer comando falla y el último
  no
- **THEN** el paso sale en rojo con bash 3.2 y con bash 5

### Requirement: Un paso en rojo no corta la verificación

Tras un paso en rojo, los siguientes SHALL correr y el informe SHALL salir completo, también si
`kit.conf` activa `set -e` o pone un `trap … ERR`. Con `set -E`, ese trap SHALL actuar dentro de cada
paso, y el paso SHALL salir con lo que dé.

**Límite declarado.** Un trap que acaba con éxito puede dejar el paso en verde: con bash 5 lo hacen
`return 0` y `exit 0`, y con 3.2 `exit 0` y un `exit` o un `return` sin código detrás de un comando que
sale bien, como un `echo`.

#### Scenario: Un kit.conf con set -e y un paso en rojo

- **WHEN** `kit.conf` hace `set -e` al cargarse y su primer paso falla
- **THEN** el segundo paso corre igual
- **AND** el informe nombra los dos, haya o no ficheros que mire el detector de duplicados

#### Scenario: Un trap ERR que se salta el resultado del paso

- **WHEN** `kit.conf` hace `set -E` y `trap 'return 1' ERR`, y un paso falla
- **THEN** la verificación sale en rojo y no hay firma válida
