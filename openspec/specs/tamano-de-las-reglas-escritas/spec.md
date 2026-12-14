# tamano-de-las-reglas-escritas Specification

## Purpose

Que el tamaño de las reglas escritas de un proyecto se vea al verificar, antes de que lo que se carga
en cada sesión pase de lo que la guía de Claude Code recomienda, o de que la doc de arquitectura
deje de caber en una lectura. Lo que **no** pretende: bloquear nada ni decidir qué se recorta.

## Requirements

### Requirement: Se mide lo que se carga en cada sesión

El kit SHALL medir, en líneas y en bytes, el `CLAUDE.md` y el `AGENTS.md` de la raíz, el
`.claude/CLAUDE.md`, y los ficheros que importan con `@ruta`, hasta cuatro saltos. SHALL medir solo
los que git sigue. Una `@ruta` dentro de un bloque de código o entre comillas invertidas NO SHALL
contar como import.

#### Scenario: Un AGENTS.md importado

- **WHEN** el `CLAUDE.md` de la raíz tiene `@AGENTS.md` y `AGENTS.md` está en git
- **THEN** `AGENTS.md` se mide

#### Scenario: Un import que git no sigue

- **WHEN** `CLAUDE.md` importa un fichero de `.build/checkouts/` que git ignora
- **THEN** ese fichero no se mide

### Requirement: Se mide la doc de arquitectura que declara kit.conf

Si `kit.conf` declara `ARQUITECTURA`, con una o varias rutas separadas por espacios, el kit SHALL
medir cada una en bytes. Sin la variable NO SHALL medir ninguna doc más que las de la sesión.

#### Scenario: Sin la variable

- **WHEN** el repositorio tiene `docs/ARQUITECTURA.md` y `kit.conf` no declara `ARQUITECTURA`
- **THEN** esa doc no se mide

### Requirement: Los topes son fijos

Un fichero de los que se cargan en cada sesión SHALL pasar del tope con más de 200 líneas o más de
25 600 bytes. Una doc de `ARQUITECTURA` SHALL pasar con más de 51 200 bytes. `kit.conf` NO SHALL
poder cambiar estos topes.

#### Scenario: Líneas largas

- **WHEN** un `AGENTS.md` tiene 150 líneas y 26 000 bytes
- **THEN** pasa del tope, por bytes

#### Scenario: Una doc de arquitectura grande

- **WHEN** la doc de `ARQUITECTURA` tiene 65 158 bytes
- **THEN** pasa del tope

### Requirement: La verificación avisa sin bloquear

Si un fichero medido pasa de su tope, el informe de `verifica.sh` SHALL llevar un aviso con cada uno:
su ruta, su medida y su tope. El aviso NO SHALL cambiar el resultado de la verificación, la firma ni
la puerta de commit. Sin ningún fichero por encima, el informe NO SHALL nombrar los topes.

#### Scenario: Un AGENTS.md de 389 líneas

- **WHEN** se verifica, con todos los pasos en verde, un repositorio cuyo `CLAUDE.md` importa un
  `AGENTS.md` de 389 líneas
- **THEN** el informe avisa de 389 líneas sobre 200
- **AND** la verificación firma en verde

#### Scenario: Por debajo de los topes

- **WHEN** el `AGENTS.md` tiene 200 líneas y menos de 25 600 bytes
- **THEN** el informe no nombra los topes

### Requirement: /kit-estado dice el tamaño

`/kit-estado` SHALL decir en una línea si algún fichero medido pasa de su tope, con su medida, o que
ninguno pasa. SHALL medir con la misma función que la verificación, y NO SHALL escribir nada.

#### Scenario: Preguntar no cambia nada

- **WHEN** se invoca `/kit-estado` en un repositorio con un `AGENTS.md` por encima del tope
- **THEN** la línea lo dice, con su medida
- **AND** `git status --porcelain` no cambia
