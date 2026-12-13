## ADDED Requirements

### Requirement: Las referencias de kit.conf se localizan

Si `kit.conf` declara `REFERENCIAS`, `doc-paquetes.sh` SHALL listarlas antes que las dependencias,
cada una con la ruta en la que la encontró y lo que trae: `AGENTS.md`, artículos de DocC y
ejemplos. Una referencia por ruta SHALL resolverse desde la raíz del repositorio, o desde `~`. Una
`paquete:<Nombre>` SHALL buscarse entre las dependencias resueltas del proyecto, y SHALL salir una
sola vez, como referencia.

#### Scenario: Una referencia fuera del repositorio

- **WHEN** `kit.conf` declara una referencia con la ruta de otro clon, y esa ruta tiene `AGENTS.md`
  y un catálogo de DocC
- **THEN** la salida la nombra como referencia, con su ruta resuelta
- **AND** nombra su `AGENTS.md` y sus artículos

#### Scenario: Una referencia que es una dependencia

- **WHEN** `kit.conf` declara `paquete:AppFoundation` y el proyecto tiene AppFoundation resuelto en
  `.build/checkouts/`
- **THEN** AppFoundation sale como referencia
- **AND** no sale otra vez entre las dependencias

### Requirement: Las referencias salen también en un repositorio Gradle

En un repositorio Gradle sin paquetes Swift, `doc-paquetes.sh` SHALL listar las referencias de
`kit.conf` igual que en uno Swift, antes del aviso de que sus dependencias son binarios de Gradle.

#### Scenario: Una app KMP que sigue a AppFoundation

- **WHEN** se corre `doc-paquetes.sh` en un repositorio con `settings.gradle.kts`, sin ningún
  `Package.swift`, y con una referencia en `kit.conf`
- **THEN** la salida lista la referencia
- **AND** después dice que las dependencias de Gradle no traen `AGENTS.md`
- **AND** sale con 0

### Requirement: Una referencia que no está no es un error

Una referencia cuya ruta no existe, o una `paquete:` que no está resuelta, SHALL salir como tal,
con la URL que declare `kit.conf` si la declara, y `doc-paquetes.sh` SHALL seguir y salir con 0.
NO SHALL clonar ni descargar nada.

#### Scenario: Otra máquina

- **WHEN** `kit.conf` declara una referencia con una ruta que no existe en esta máquina y una URL
- **THEN** la salida dice que no está y da la URL
- **AND** sale con 0, sin tocar la red
